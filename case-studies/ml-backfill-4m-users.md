---
layout: page
title: "How I Backfilled ML Predictions for 4.4M Users Without Breaking Postgres (or Firing 115K Accidental LLM Calls)"
subtitle: Solving the Streaming Cold-Start Paradox with Right-Sized Iceberg Batch, Cross-Pillar Guardrails, and Production Canaries
share-title: "Data Nautical | Backfilling ML Predictions for 4.4M Users Safely"
---

<!--
Tags:
#MLOps #PySpark #ApacheIceberg #Kafka #Backfill #DistributedSystems #Kubernetes #ProductionSafety
-->

[Pedro Marques](https://www.linkedin.com/in/paguasmar/)

## TL;DR

**Problem**: 4M+ existing users had zero live ML predictions, and a naive backfill risked saturating Postgres and firing 115K accidental LLM calls.

**Solution**:
- Right-sized Iceberg batch (8 pods vs. 30)
- Resumable, throttled Kafka publisher
- Monolith batch caps, watermarks, and LLM suppression

**Impact**:
- **319K → 4.42M** live scored users (~97% eligible)
- **2 / 52** primary DB canary pool usage (0 errors)
- **0** accidental LLM calls (115K prevented)

---

Once our real-time ML stream was scoring new signups in under 3 seconds, 93% of our 4M+ existing users still had zero live predictions. Here's how I backfilled 4.42M users safely, with zero database incidents and without triggering 115K accidental LLM calls.

## The Problem: The Cold-Start Paradox of Streaming State

When we proposed a daily batch pipeline alongside our **RocksDB** stream, peers asked: *"If RocksDB holds 4M users in state without OOMs, why build batch at all?"*

Because **RocksDB solves steady-state memory, not history.**

![The Cold-Start Paradox: Why RocksDB Alone Doesn't Solve Historical Coverage](/imgs/case-studies/ml-backfill-4m-users/cold_start_paradox.png)

A new streaming job starts at `startingOffsets=latest` with 7-day Kafka retention and receives only incremental webhooks (2–3 transactions at a time). Without data-lake bootstrapping, existing users would miss 179 days of history and get degraded features for up to **six months**.

## The Solution: Decoupled, Guardrailed 4.42M-User Backfill

![Guardrailed 4.42M-User ML Backfill Architecture](/imgs/case-studies/ml-backfill-4m-users/architecture_backfill.png)

To avoid hammering live ML pods or cloning an oversized Spark cluster, I built a 4-step isolated pipeline:

- **Right-sized Iceberg batch (8 executors / 86 GiB vs. 30 / 486 GiB)** on compacted silver tables, scoring **4.14M users in ~3.5 hours** with 0 OOMs.
- **Athena `UNLOAD` + K8s Batch ML Job** reusing the serving model image, with zero load on live ML pods or Postgres and zero model drift.
- **Resumable Kafka publisher (`retries=0`, `--start-after-key`, `do-not-disrupt`)** tagging messages with `X-Run-Source: batch` and `X-Batch-Snapshot-At`.
- **Rails monolith guardrails** capping batches at 50, skipping stale writes via snapshot watermarks, and suppressing downstream LLM triggers.

I don't write Ruby daily, so AI coding agents drafted the Rails PRs and K8s scaffolding while I audited cross-team risks, reviewed every line with owning engineers, and gated rollout on live canaries.

## The Real Engineering Challenges (Where Code Generation Isn't Enough)

### 1. Catching ~115K Accidental LLM Calls Across Team Seams

Reading the Rails Kafka consumer before ramping revealed a hidden bomb: persisting a prediction emitted a domain event that triggered another AI pillar's **async LLM enrichment worker**. A blind 4.3M-user backfill would have fired **~115,000 unnecessary LLM calls** on another team's budget. I aligned with their lead, shipped the `X-Run-Source: batch` suppression PR myself, and verified zero LLM triggers in telemetry.

### 2. Gating Rollout on Live Production Canaries

Instead of trusting green unit tests before 4.4M primary Postgres writes, I ran two live canaries:

- On a **1,000-user DB canary**, capping consumer batches at 50 kept Postgres pool usage flat at **2 / 52** with zero lock spikes.
- On a **100-user staleness canary**, the `X-Batch-Snapshot-At` watermark cleanly skipped **99 / 100** already-fresh Day-0 users.

### 3. Low-Level Runtime Bugs at 4M+ Scale

- Vectorizing per-user folding cut 5K-transaction loops **16.9× (59.3ms → 3.51ms)** and passed Python tests, then crashed Spark's JVM Razorvine unpickler on `numpy.dtype` scalars. Casting to native `float` and adding a pickle regression test fixed it permanently.
- A nested-quantifier regex normalizing masked bank descriptions hung a Spark partition at 85% CPU ($O(2^N)$ ReDoS). Rewriting it to linear time cut 80-char strings from **>30s to 0.08ms (>200,000× speedup)**.

### 4. Operational Resilience Under Live Load

- Karpenter node TTLs evicted our publisher pod four times mid-run. Upfront `retries=0` and `--start-after-key` prevented duplicate replays; adding `do-not-disrupt` fixed it permanently and was immediately adopted by another Tech Lead.
- At 82% completion on Friday night, another team's job spiked shared consumer CPU to 100%. Rather than shipping risky pre-holiday infra, I coordinated a brief pause of their incremental job so our backfill finished cleanly.

## The Results: 319K to 4.42M Live Users with Zero Incidents

| **Metric** | **Before / Naive** | **Shipped Pipeline** | **Impact** |
| :--- | :--- | :--- | :--- |
| **Live Coverage** | 319K users | **4.42M users** (~97% eligible) | **13.8× expansion** |
| **Detected Accounts** | New signups only | **5M+ across ~2.85M users** | Full-base rollout |
| **Spark Batch Size** | 30 pods / 486 GiB | **8 pods / 86 GiB** (3.5h) | **73% fewer pods** |
| **DB & LLM Safety** | Uncapped + 115K LLMs | **2/52 pool**, **99/100** skips | **0 errors, 0 LLMs** |
| **Folding & Regex** | 59.3ms; >30s hang | **3.51ms**; **0.08ms** | 16.9× / >200K× faster |

### Business & Organizational Impact

- Closed a quarterly OKR with **~97% of eligible active users** scored in production Postgres.
- Protected primary DB health and prevented ~115K accidental cross-pillar LLM calls.
- Created a reusable Karpenter-safe publishing pattern adopted by neighboring ML pipelines.

## Key Learnings

- Backfills are distributed systems problems whose real risks live across Karpenter, Kafka, and Postgres pools.
- Audit downstream consumers before ramping. Ten minutes in the monolith prevented ~115K accidental LLM calls.
- Gate large-scale ramps on live canaries. Measuring `2/52` DB load made 4.42M writes boring.

Part 1: **[From Shared-DB Outages to <270ms Streaming](/case-studies/zero-db-streaming-ml)**

Planning a high-scale ML backfill? Contact us today!

[Contact Us](/contact){: .btn .btn-primary }

---

## Appendix

### Appendix A: Batch Cluster Right-Sizing

| **Resource** | **Reference Underwriting Template** | **Right-Sized ML Batch Job** | **Reduction** |
| :--- | :--- | :--- | :--- |
| Executors | 30 pods | **8 pods** | **-73%** |
| Total Memory | 486 GiB | **86 GiB** | **-82%** |
| vCPUs | 62 vCPUs | **17 vCPUs** | **-73%** |
| Full-Base Runtime (4.14M users) | N/A | **3h 36m** (0 OOMs) | Automated daily Airflow DAG |

### Appendix B: Production Canary Verification Log

| **Gate** | **Sample Size** | **Target Check** | **Observed Production Telemetry** |
| :--- | :--- | :--- | :--- |
| DB Write Safety | 1,000 users | Postgres connection pool & lock wait | **2 / 52** active connections; 0 lock spikes |
| Stale-Write Protection | 100 fresh users | `X-Batch-Snapshot-At` watermark guard | **99 / 100** already-fresh users skipped |
| Downstream LLM Isolation | Full 4.42M run | `X-Run-Source: batch` event suppression | **0** batch-triggered LLM context events |

### Appendix C: Tech Stack

PySpark, Apache Iceberg, AWS Athena (`UNLOAD`), Apache Airflow (KubernetesPodOperator), Kubernetes (EKS + Karpenter), Apache Kafka (Avro), Ruby on Rails (Karafka consumer), PostgreSQL, Grafana / Coralogix.
