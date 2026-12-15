---
layout: page
title: "How I Resurrected a Disabled ML Service: From Shared-DB Outages to <270ms Streaming"
subtitle: Eliminating Noisy-Neighbor Database Degradation and 28s Latencies with Isolated RocksDB Streaming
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
- Isolated PySpark + RocksDB streaming
- End-to-end telemetry built alongside delivery
- Fast indexed SELECTs monitored instead of a second stream

**Impact**:
- **<270ms p95** inference latency (down from 28s)
- **~3s p95** end-to-end latency (<6s SLA)
- **0** heavy Postgres queries (down from ~180K/day)

---

We built an ML service that prompts ~40K blocked signups/month to link missing accounts and qualify for a $300M+ ARR product. Under load, it hammered a shared Postgres replica and hit 28s p95. Here's how I rebuilt it on RocksDB streaming to reach <270ms.

## The Problem: A Slow Noisy Neighbor Taking Down Shared Infrastructure

Right after bank connection, v1 ran synchronously over HTTP: it executed a heavy **180-day multi-`LEFT JOIN LATERAL` query** on a shared Postgres read replica and computed behavioral features in Python on the fly. Under load, it broke in two ways:

- It degraded other services by consuming **>50% of replica DB time**, spiking replication lag to **215–660s** across 5 incidents while a sibling replica with no ML reads sat at **0s lag**.
- Even after cutting batch sizes (`50 → 20 → 10`), inference stalled at **~28s p95** with **23K production errors** and 30-minute background queue backups.

Re-enabling it triggered another outage within **26 hours**, forcing a second shutoff. To turn it back on, we needed **0 heavy Postgres queries** and **<6s** end-to-end latency.

## The Solution: Isolated Hybrid Streaming

![Real-Time ML Feature Pipeline: Before vs. After](/imgs/case-studies/zero-db-streaming-ml/architecture_streaming.png)

Every design choice traded localized overhead for lower blast radius and faster delivery:

- Although sharing the existing streaming feature pipeline would have cut compute costs, our model was still iterating on features (pruning 19 zero-gain ones), so it wasn't worth risking ML services on the critical path of a $300M+ ARR product. I ran an isolated PySpark + RocksDB stream instead.
- To keep that isolation reversible instead of creating permanent duplicate infrastructure, I kept our stream's trigger logic, schemas, and optimizations aligned with the core pipeline so both could merge cleanly once features stabilized.
- A few remaining features lived on a different event lifecycle and couldn't share the main stream's trigger, but only required simple indexed `SELECT`s. Rather than spending weeks building a second streaming pipeline, I kept those queries monitored with a clear fallback to stream them if they ever caused load, which proved unnecessary.
- Because onboarding could tolerate eventual consistency under a `<6s` SLA, holding synchronous HTTP connections open across feature computation and inference wasn't viable. I traded request-response simplicity for async Kafka/Avro, isolating the backend from ML latency spikes.

I broke the architecture into scoped tickets and ran AI agents in parallel like mid-level engineers, questioning their choices. System design and metrics stayed mine. That paid off when an agent wrongly marked the work done because it confused ML latency with our end-to-end SLA.

## The Real Engineering Challenges (Where Code Generation Isn't Enough)

### 1. Controlled Duplication Over Fragile Cross-Stream Coupling

Our model relied on a few shared features already computed by the core streaming pipeline, but joining both Redis views at inference failed. A race condition between the two streams caused **100% skipped predictions**. Papering over the race with sleep-and-requeue retries on the ML service (as an AI agent suggested) was fragile, and merging early into the core pipeline meant repeated schema changes that had previously caused downtime on $300M+ ARR critical-path ML services. Instead, I ran the memory math (Appendix A) and duplicated those shared features inside our isolated stream so one job writes the full feature vector atomically.

### 2. Catching Silent Production Failures Beyond Unit Tests

Live telemetry caught two silent regressions that passed CI:

- New signups with zero records were getting stuck. I gave an AI agent more autonomy to fix it, and its change (making the stream emit even for users with zero records) passed every unit test. In production, live inference success dropped nearly in half. Because stream events didn't distinguish new signups from existing users, the change corrupted existing users' cached features and broke trigger-logic parity with the core pipeline. We reverted and handled zero-record signups in the backend with a timeout job, reinforcing why agents can fix local bugs but shouldn't own cross-system boundaries.
- A pinned base image kept CI green and deployments healthy while silently serving stale shared library code across three production streams, caught only by auditing live runtime logs.

### 3. Cross-Team & Platform Hardening

- Our dashboard caught the core streaming pipeline stuck in a checkpoint deserialization crash loop after a schema change. I shipped a backward-compatible zero-padding fix that recovered it without wiping state.
- Fresh Spark deployments routinely crashed on missing S3 checkpoint directories, forcing manual CLI fixes during incidents. I traced the bug to our shared checkpoint manager and shipped a self-healing startup and IAM fix across the whole platform.

### 4. Blameless End-to-End Latency Attribution

Tuning Spark streaming and Kafka cut stream lag **14×**, yet end-to-end p95 still breached our 6s SLA. Tracing all **275 slow users** across **4,896 signups** pinned down the real bottlenecks:

![Why Tuning the ML Model Wouldn't Fix Our 6s SLA](/imgs/case-studies/zero-db-streaming-ml/e2e_tail_attribution.png)

Objective attribution aligned backend and platform teams fast. Isolating the backend onto a dedicated Kafka consumer group and triggering once per user (instead of on partial intermediate batches) brought live end-to-end latency to **2.5–3.0s p95** across ~10K signups/day, while proving Spot evictions only hit p99 so we kept Spot savings.

## The Results: From Disabled to Sub-3s Streaming

| **Metric** | **Legacy Postgres** | **Rebuilt Stream** | **Impact** |
| :--- | :--- | :--- | :--- |
| **Inference p95** | ~28,000 ms | **<270 ms** (110ms p50) | **100×+ faster** |
| **Spark Stream Lag p95** | 31.45 s | **2.18 s** (RocksDB) | **14× faster** |
| **End-to-End p95** | ~40 s | **2.5–3.0 s** | **Beats <6s SLA** |
| **Heavy Postgres Queries** | ~180K/day (>50% DB time) | **0** (simple indexed SELECT) | **Zero outages** |
| **DLQ / Errors** | Frequent timeouts | **0 DLQ** | Legacy HTTP retired |

### Business & Organizational Impact

- Restored real-time onboarding prompts for ~10K daily signups with zero heavy Postgres load.
- Hardened the shared Spark platform for all teams (S3 startup fix + core stream crash recovery).
- Saved weeks of engineering time by avoiding a premature second streaming pipeline once production telemetry confirmed simple indexed lookups added negligible DB load.

## Key Learnings

- Verify in production as fast as you ship, because live telemetry catches silent bugs green tests miss.
- Controlled duplication pays off when blast radius is isolated and the consolidation path is explicit.
- Blameless data accelerates cross-team fixes. Attributing 74% of tail latency ended guesswork.

Next: **[Backfilling 4.4M Users Safely](/case-studies/ml-backfill-4m-users)**

Dealing with database-bound ML services? Contact us today!

[Contact Us](/contact){: .btn .btn-primary }

---

## Appendix

### Appendix A: Controlled Duplication Math

| **Design Option** | **State Footprint** | **Blast Radius & Operational Risk** |
| :--- | :--- | :--- |
| Merge into shared core stream | Shared 300+ MB state | High (discovery feature churn risks core schema & checkpoint resets) |
| Join 2 independent Redis views at inference | Split across 2 jobs | High (cross-stream race condition caused 100% skipped predictions) |
| **Isolated stream + 11 duplicated shared features** | **+5 KB/user (~50 MB / 10K daily signups; zero added pods/RAM)** | **Zero impact on core stream; atomic write; separated fields for v2 merge** |

### Appendix B: End-to-End Latency Attribution (`n = 4,896` Users, 275 Slow `>6s`)

| **Root Cause** | **Share of Slow Users** | **Users Affected** | **Observed Symptom** |
| :--- | :--- | :--- | :--- |
| Backend Kafka consumer rebalances | **47.6%** | 131 | 36–329s pauses during monolith deploys on shared consumer group |
| Kubernetes Spot executor evictions | **26.5%** | 73 | 36 streaming executors lost across 16 hours |
| Upstream batch sequencing | **25.8%** | 71 | Multi-stage webhook delivery (`30d` → `365d`) |
| Async ML Service | **0.0%** | 0 | Steady 110ms p50 / 270ms p95, 0 DLQ |

### Appendix C: Tech Stack

PySpark Structured Streaming, RocksDB state store, Apache Kafka (Avro), Feast / Redis online feature store, Python (FastAPI async consumer), Kubernetes (AWS EKS), Terraform, Prometheus / Grafana / Coralogix.
