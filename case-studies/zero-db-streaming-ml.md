---
layout: page
title: "From Shared-DB Outages to <270ms ML Streaming"
subtitle: Rebuilding a Disabled ML Service with Isolated Streaming
share-title: "Data Nautical | From Shared-DB Outages to <270ms ML Streaming"
---

<!--
Tags:
#MLOps #StreamingArchitecture #PySpark #RocksDB #FeatureStore #Observability #DataEngineering
-->

[Pedro Marques](https://www.linkedin.com/in/paguasmar/)

## TL;DR

**Problem**: An ML service powering onboarding prompts for ~40K blocked signups/month was hammering a shared Postgres replica, degrading other services, and hitting 28s p95.

**Solution**:
- Isolated streaming feature pipeline
- End-to-end telemetry built alongside delivery
- Fast indexed SELECTs monitored instead of a second stream

**Impact**:
- **<270ms p95** inference latency (down from 28s)
- **~3s p95** end-to-end latency (<6s SLA)
- **0** heavy Postgres queries (down from ~180K/day)

---

We built an ML service that prompts ~40K blocked signups/month to link missing accounts and qualify for a $300M+ ARR product. Under load, it hammered a shared Postgres replica and hit 28s p95. Here's how I rebuilt it on isolated streaming to reach <270ms.

## The Problem: A Slow Noisy Neighbor Taking Down Shared Infrastructure

Right after signup, v1 ran synchronously over HTTP: it executed a heavy **180-day multi-`LEFT JOIN LATERAL` query** on a shared Postgres read replica and computed behavioral features in Python on the fly. Under load, it broke in two ways:

- It degraded other services by consuming **>50% of replica DB time**, spiking replication lag to **215–660s** across 5 incidents while a sibling replica with no ML reads sat at **0s lag**.
- Even after repeatedly shrinking request batch sizes, inference stalled at **~28s p95** with **23K production errors** and 30-minute background queue backups.

Re-enabling it triggered another outage within **26 hours**, forcing a second shutoff. To turn it back on, we needed **0 heavy Postgres queries** and **<6s** end-to-end latency.

## The Solution: Isolated Hybrid Streaming

![Real-Time ML Feature Pipeline: Before vs. After](/imgs/case-studies/zero-db-streaming-ml/architecture_streaming.png)

Every design choice traded localized overhead for lower blast radius and faster delivery:

- Although sharing the existing streaming feature pipeline would have cut compute costs, our model was still iterating on features (pruning low-signal features), so it wasn't worth risking ML services on the critical path of a $300M+ ARR product. I ran an isolated streaming pipeline instead.
- To keep that isolation reversible instead of creating permanent duplicate infrastructure, I kept our stream's trigger logic, schemas, and optimizations aligned with the core pipeline so both could merge cleanly once features stabilized.
- A few remaining features lived on a different event lifecycle and couldn't share the main stream's trigger, but only required simple indexed `SELECT`s. Rather than spending weeks building a second streaming pipeline, I kept those queries monitored with a clear fallback to stream them if they ever caused load, which proved unnecessary.
- Because onboarding could tolerate eventual consistency under a `<6s` SLA, holding synchronous HTTP connections open across feature computation and inference wasn't viable. I traded request-response simplicity for async Kafka, isolating the Backend Service from ML latency spikes.

I broke the architecture into scoped tickets and ran AI agents in parallel like mid-level engineers, questioning their choices. System design and metrics stayed mine. That paid off when an agent wrongly marked the work done because it confused ML latency with our end-to-end SLA.

## The Real Engineering Challenges

### 1. Negotiating an Isolated Stream Under Platform Pushback

Data Platform and Platform Engineering pushed back on running a second stream over duplicate infrastructure costs and maintaining two pipelines long-term. Yet modifying the core stream during feature iteration risked downtime on $300M+ ARR models, and reading both streams' feature views at inference hit a race condition causing **100% skipped predictions**. I aligned with the core pipeline owner, proved in an RFC that duplicating shared features in our stream fixed the race with minimal memory (Appendix A), and won same-day Platform sign-off by scoping it to new signups with aligned schemas for a future merge.

### 2. Unifying Siloed Observability Around Honest End-to-End Metrics

The Backend Service and Async ML Service were tracked on separate dashboards in different tools. Leadership looking at the ML dashboard saw ~200ms latency and assumed onboarding was healthy while real users waited over 10s end-to-end. I proposed merging both views into one shared dashboard with our backend engineer, standardizing on the dashboard leadership already used, and deliberately replaced my flattering ML latency panel at the top with end-to-end latency while keeping ML latency beside it for stage-level triage. That exposed the true user wait time to leadership and gave both teams one source of truth for the SLA.

### 3. Turning Latency Attribution Into Priority Trade-Offs and Cost Discipline

Tuning Spark cut stream lag **14×**, yet end-to-end latency still breached the SLA. Tracing every stage proved Backend Service consumer rebalances caused almost half of all breaches, with Spark Spot evictions second (Appendix B). When our PM pushed back on relaxing the SLA despite my limited capacity, we aligned on priorities, moving non-ML fixes off my queue and delegating consumer-group isolation to Backend. When Data Platform questioned moving Spark off Spot, I re-checked the data, confirmed evictions were rare outliers outside our SLA, and kept Spot to avoid overpaying. Once Backend's fix landed, end-to-end latency beat the SLA.

## The Results: From Disabled to Sub-3s Streaming

| **Metric** | **Before** | **After** | **Impact** |
| :--- | :--- | :--- | :--- |
| **Inference p95** | ~28 s (legacy Postgres) | **<270 ms** (110ms p50) | **100×+ faster** |
| **End-to-End p95** | Disabled (HTTP timeouts) | **2.5–3.0 s** | **Beats <6s SLA** |
| **Spark Stream Lag p95** | 31.5 s (untuned stream) | **2.2 s** | **14× faster** |
| **Heavy Postgres Queries** | ~180K/day (>50% DB time) | **0** | **Zero outages** |
| **DLQ / Errors** | 23K errors / timeouts | **0 DLQ** | Legacy HTTP retired |

### Business & Organizational Impact

- Re-enabled real-time onboarding inference across all daily signups with zero heavy Postgres load, powering live product prompts and experiments.
- Aligned Data Platform, Platform Engineering, and Backend around a reversible streaming boundary and one shared end-to-end dashboard.
- Saved weeks of engineering time by avoiding a premature second streaming pipeline once production telemetry confirmed simple indexed lookups added negligible DB load.

## Key Learnings

- Controlled duplication beats premature consolidation when blast radius is high, provided scope guardrails and aligned schemas keep a future merge clean.
- Honest end-to-end metrics beat flattering local ones by aligning leadership and owning teams around real user wait time.
- End-to-end attribution is a roadmap tool, letting you trade off capacity with product, delegate fixes to owning teams, and avoid unnecessary infra spend.

Dealing with database-bound ML services? Contact us today!

[Contact Us](/contact){: .btn .btn-primary }

---

## Appendix

### Appendix A: Controlled Duplication Math

| **Design Option** | **State Footprint** | **Blast Radius & Operational Risk** |
| :--- | :--- | :--- |
| Merge into shared core stream | Shared 300+ MB state | High (discovery feature churn risks core schema & checkpoint resets) |
| Read from 2 independent Redis views at inference | Split across 2 jobs | High (cross-stream race condition caused 100% skipped predictions) |
| **Isolated stream + 11 duplicated shared features** | **+5 KB/user (~50 MB / 10K daily signups; zero added pods/RAM)** | **Zero impact on core stream; atomic write; separated fields for v2 merge** |

### Appendix B: End-to-End Latency Attribution (`n = 4,896` Users, 275 Slow `>6s`)

| **Root Cause** | **Share of Slow Users** | **Users Affected** | **Observed Symptom** |
| :--- | :--- | :--- | :--- |
| Backend Service Kafka consumer rebalances | **47.6%** | 131 | 36–329s pauses during Backend Service deploys on shared consumer group |
| Kubernetes Spot executor evictions | **26.5%** | 73 | 36 streaming executors lost across 16 hours |
| Upstream batch sequencing | **25.8%** | 71 | Multi-stage webhook delivery (partial → full history) |
| Async ML Service | **0.0%** | 0 | Steady 110ms p50 / 270ms p95, 0 DLQ |

### Appendix C: Tech Stack

PySpark Structured Streaming, RocksDB state store, Apache Kafka (Avro), Feast / Redis online feature store, Python (FastAPI async consumer), Kubernetes (AWS EKS), Terraform, Prometheus / Grafana / Coralogix.
