# Case Study Reference: Templates, Diagrams & Anonymization

## 1. Case Study Markdown Template

**TL;DR calibration (Good vs. Bad):**
- ✅ Good: `An ML service powering onboarding prompts for ~40K blocked signups/month was hammering a shared Postgres replica, degrading other services, and hitting 28s p95.`
- ❌ Bad: `A flagship onboarding ML service had to be shut off twice in production: it was hammering a shared Postgres read replica (>50% of total DB time, cascading into 215–660s replica lag and 30-minute background queue backups across other services) while suffering 7–44s p95 latencies and constant HTTP timeouts itself.`

**Intro calibration (Good vs. Bad — must be 250–310 chars):**
- ✅ Good (254 chars, active customer/business impact + honest addressable volume): `We built an ML service that prompts ~40K blocked signups/month to link missing accounts and qualify for a $300M+ ARR product. Under load, it hammered a shared Postgres replica and hit 28s p95. Here's how I rebuilt it on RocksDB streaming to reach <270ms.`
- ❌ Bad (passive internal verb "flag" sounds like an unactioned dashboard): `We built an ML service to flag incomplete user profiles during onboarding—helping ~40K blocked signups/month qualify for a $300M+ ARR product...`
- ❌ Bad (inflated upper-bound % implying 100% addressability): `...helping recover 15–20% of signups who fail eligibility...`

**`## The Solution` bullet calibration (Good vs. Bad):**
- ✅ Good (explicit cost vs. blast-radius trade-off, Staff-level, zero em-dashes): `Although sharing the existing streaming feature pipeline would have cut compute costs, our model was still iterating on features (pruning 19 zero-gain ones), so it wasn't worth risking ML services on the critical path of a $300M+ ARR product. I ran an isolated PySpark + RocksDB stream instead.`
- ✅ Good (Staff systems-design altitude, passes cold-reader test): `To keep that isolation reversible instead of creating permanent duplicate infrastructure, I kept our stream's trigger logic, schemas, and optimizations aligned with the core pipeline so both could merge cleanly once features stabilized.`
- ✅ Good (pure architectural boundary + explicit fallback plan, zero product-model baggage or raw micro-metrics): `A few remaining features lived on a different event lifecycle and couldn't share the main stream's trigger, but only required simple indexed SELECTs. Rather than spending weeks building a second streaming pipeline, I kept those queries monitored with a clear fallback to stream them if they ever caused load, which proved unnecessary.`
- ✅ Good (non-obvious sync-vs-async trade-off tied to SLA & fault isolation): `Because onboarding could tolerate eventual consistency under a <6s SLA, holding synchronous HTTP connections open across feature computation and inference wasn't viable. I traded request-response simplicity for async Kafka/Avro, isolating the backend from ML latency spikes.`
- ❌ Bad (feature description with no explicit trade-off): `Standalone PySpark + RocksDB stream instead of sharing the strict-SLA credit underwriting stream while our model was actively iterating (pruning 19 zero-gain features).`
- ❌ Bad (narrates what the architecture diagram already shows with zero non-obvious trade-off): `Moving inference to async Kafka/Avro consumers removed HTTP timeout cascades and retired the legacy pods.`
- ❌ Bad (generic observability bullet in `## The Solution` — reads like a checklist item; weave monitoring into trade-offs and prove it via real catches in `## The Real Engineering Challenges`): `Building end-to-end telemetry alongside delivery (Spark lag, funnels, DB load, upstream health) caught silent regressions that passed CI.`

**AI workflow paragraph calibration (Good vs. Bad — keep ≤260 chars, zero em-dashes):**
- ✅ Good (explicit Staff ownership of decomposition + parallel orchestration + clear human-owned proof, zero redundant metrics or em-dashes): `I broke the architecture into scoped tickets and ran AI agents in parallel like mid-level engineers, questioning their choices. System design and metrics stayed mine. That paid off when an agent wrongly marked the work done because it confused ML latency with our end-to-end SLA.`
- ❌ Bad (passive phrasing hides who designed and broke down the work): `I ran AI agents in parallel across scoped tickets...`
- ❌ Bad (mangles readability by cramming redundant numbers into a compressed clause or uses `—`): `...vetoing a sleep-and-requeue hack and catching it call our <6s OKR met from <270ms ML latency alone.`
- ❌ Bad (sounds hands-off and generic): `I delegated cross-repo boilerplate (PySpark, Terraform, Grafana) to AI coding agents, spending my time on architecture boundaries, live verification dashboards, and diff reviews.`
- ✅ Good (Staff systems-design altitude, passes cold-reader test — reversible divergence, zero unintroduced context): `To keep that isolation reversible instead of creating permanent duplicate infrastructure, I kept our stream's trigger barriers, schemas, and optimizations aligned with the core pipeline so both could merge cleanly once features stabilized.`
- ✅ Good (pure architectural boundary + explicit fallback plan, zero product-model baggage or raw micro-metrics): `A few remaining features lived on a different event lifecycle and couldn't share the main stream's trigger, but only required simple indexed SELECTs—so rather than spending weeks building a second streaming pipeline, I kept those queries monitored with a clear fallback to stream them if they ever caused load, which proved unnecessary.`
- ❌ Bad (drags in internal product entity names instead of explaining the architectural boundary): `Rather than spending weeks building a second streaming feature pipeline just for account metadata, I kept simple indexed account SELECTs...`
- ❌ Bad (unexplained acronym + raw micro-metrics forcing the reader to judge scale): `Keeping lightweight indexed account SELECTs (~5ms p95, 0.3 QPS, <0.01 active sessions) saved weeks of premature CDC work...`
- ❌ Bad (fails cold-reader test — references "cross-stream joins" without ever explaining that another stream owned part of the features): `I made the stream self-contained (avoiding fragile cross-stream joins at inference)...`
- ❌ Bad (tactical micro-detail / opaque insider shorthand in `## The Solution` — save KB math & exact counts for Challenges/Appendix): `Accepting small duplication of 11 simple transaction counters (~5 KB/user, <0.15% cluster capacity) inside our stream...`

Save as `case-studies/<slug>.md`:

```markdown
---
layout: page
title: "How I [Outcome]: From [Concrete Pain] to [Verified Result]"
subtitle: [Mechanism + key architectural differentiators]
share-title: "Data Nautical | [Short Punchy Title]"
---

<!--
Tags:
#MLOps #DataEngineering #RelevantTag1 #RelevantTag2
-->

[Pedro Marques](https://www.linkedin.com/in/paguasmar/)

## TL;DR

**Problem**: [ONE crisp sentence (~10–25 words). Core systemic pain + ONE headline value. No ranges (`7–44s`, `215–660s`), no incident backstory.]

**Solution**:
- [Short bullet 1, <=10 words]
- [Short bullet 2, <=10 words]
- [Short bullet 3, <=10 words]

**Impact**:
- **[Single clean value]** [metric] (down from [baseline])
- **[Single clean value]** [metric]
- **[Single clean value]** [metric]

---

[ONE single punchy paragraph: 2–3 sentences, 250–310 characters (~40–50 words). Setup + pain, ending with "Here's how I ...". Measure char count! Put series cross-links at the bottom above the CTA.]

## The Problem: [Sharp Descriptive Heading]

[Explain how v1 worked, why it failed under production load, and the exact multi-dimensional blast radius (other services degraded, direct latency/errors, cascading failures, why disabling/patching failed).]

## The Solution: [Sharp Descriptive Heading]

![Diagram Alt Text](/imgs/case-studies/<slug>/architecture.png)

[3–5 crisp bullets explaining *each major design choice and why alternatives were rejected*.]

*[Optional 1–2 sentence plain paragraph (no `Workflow note:` prefix) only if AI coding agents played a meaningful role; focus on architecture, live verification dashboards, diff review, and production auditing.]*

## The Real Engineering Challenges

### 1. [Cross-Team Architectural Negotiation / Blast Radius Trade-Off]
### 2. [Cross-Functional Prioritization, Delegation, or Cost Discipline]
### 3. [Honest End-to-End Observability or Shared Platform Hardening]

*[Optional second visual ONLY if it reinforces Staff-level architecture or scale/trade-off signal — never burn a full-width chart on a narrow debug query whose numbers belong in one sentence + an Appendix table.]*

## The Results: [Before -> After Summary]

| **Metric** | **Before / Legacy Baseline** | **After / Shipped System** | **Impact** |
| :--- | :--- | :--- | :--- |
| **[Metric 1]** | [Old verified value] | **[New verified value]** | **[Multiplier / Delta]** |

### Business & Organizational Impact

- [Business / OKR / customer outcome]
- [Cross-team or platform-wide leverage]
- [Time or cost saved]

## Key Learnings

- [1-sentence concrete lesson from this project.]
- [1-sentence concrete lesson from this project.]
- [1-sentence concrete lesson from this project.]

*(Optional series cross-link: Next in this series: **[Part 2 Title](/case-studies/<part-2-slug>)**)*

[1-line consulting question matching this case study's theme]? Contact us today!

[Contact Us](/contact){: .btn .btn-primary }

---

## Appendix

### Appendix A: [Sizing / Trade-Off Math Table]

### Appendix B: [Attribution / Canary Verification Log]

### Appendix C: Tech Stack

[Comma-separated generic/public stack list: PySpark, RocksDB, Apache Kafka, Redis, Kubernetes, Terraform, Grafana, etc.]
```

---

## 2. `case-studies.md` Index Card Template

Insert at the top of `<div class="row">` in `case-studies.md`. Alternate badge styles between neighboring cards:
- Cyan badge: `style="background: var(--accent-cyan); color: #000;"`
- Blue badge: `style="background: var(--accent-blue); color: #FFF;"`

```html
  <div class="col-md-6 mb-4">
    <div class="card glass-card h-100 p-4 border-0 shadow-lg position-relative overflow-hidden">
      <div class="position-absolute" style="top: -20px; right: -20px; opacity: 0.05;">
        <i class="fas fa-bolt fa-10x text-white"></i>
      </div>
      <div class="card-body position-relative z-index-1">
        <span class="badge badge-primary p-2 mb-3" style="background: var(--accent-cyan); color: #000;">Category</span>
        <h4 class="card-title font-weight-bold text-white mb-3">Short Card Title (escape &lt; &gt; &amp;)</h4>
        <p class="card-text text-muted mb-4">One-sentence summary highlighting the real problem and verified outcome.</p>
        <div class="d-flex align-items-center mt-auto pt-4 border-top" style="border-color: rgba(255,255,255,0.1) !important;">
          <a href="/case-studies/<slug>" class="btn btn-outline-primary rounded-pill font-weight-bold text-uppercase mr-3">Read Study</a>
          <small class="text-muted ml-auto"><i class="fas fa-clock mr-1"></i> Duration or Part X of Y</small>
        </div>
      </div>
    </div>
  </div>
```

---

## 3. SVG Diagram Style Guide (2× Retina PNG)

Keep all diagrams consistent with existing visuals in `imgs/case-studies/zero-db-streaming-ml/` and `imgs/case-studies/ml-backfill-4m-users/`:

- **Canvas:** Clean white `#FFFFFF` background, explicit `width`/`height` + matching `viewBox` (typical: `1024x560` for Before/After architecture, `960x480` for charts).
- **Font family:** `-apple-system, BlinkMacSystemFont, 'Inter', 'Segoe UI', Roboto, sans-serif` (renders crisply in macOS headless Chrome with zero webfont flake).
- **Color tokens:**
  - Title text: `#0F172A` (`font-size="22"`, bold)
  - Subtitle text: `#64748B` (`font-size="13"`)
  - **Before / Danger band:** fill `#FEF2F2`, stroke `#FCA5A5`, pill `#DC2626`, node stroke `#EF4444`, dark outcome node `#991B1B`
  - **After / Healthy band:** fill `#F8FAFC`, stroke `#CBD5E1`, pill `#059669`, core node fill `#ECFDF5` / stroke `#10B981`
  - **Data store / Redis / Iceberg:** fill `#EFF6FF`, stroke `#3B82F6`, text `#1D4ED8`
  - **Observability / Audit overlay:** dashed box, fill `#F5F3FF`, stroke `#8B5CF6`, text `#6D28D9`
  - **Warning / Fallback / Guardrail:** dashed box, fill `#FFFBEB`, stroke `#F59E0B`, text `#B45309`
- **Layout & naming rules (MANDATORY):**
  - **Recognizability & tech-agnostic component naming:** Name services and pipelines after *what they do* using universally recognized industry terms (`Streaming Feature Pipeline`, `Stream Processor`, `Async ML Service`, `Backend Service`, `Feature Store`), **not** implementation-stack combos (avoid `Isolated Spark + RocksDB Stream` or `Dedicated Consumer`). Save framework/tool details for prose and `Appendix C: Tech Stack`; only include well-known infrastructure names when they clarify the core contrast (e.g., `Kafka Topic`, `Feature Store (Redis)`, `Shared Postgres Replica`).
  - **Keep architecture diagrams clean and minimalist:** Show component names, standard icons, and meaningful arrow weights/styles — do **not** cram metric lists, bullet points, or prose explanations inside architecture boxes (keep metrics in the markdown prose and Results table).
  - **No unnecessary auxiliary bars or boxes:** Do not bolt on secondary banners (like an Observability Dashboard footer bar) when they are not part of the primary data-flow contrast; keep the canvas focused and vertically balanced between BEFORE and AFTER.
  - **All services and pipelines are stacked workers (DEFAULT):** Assume **every** service, pipeline, stream processor, batch worker, and consumer is horizontally scaled and draw it as **3 offset stacked rounded cards** (shifted `+6px, -4px` per card behind the front card). ML services add the `2-3-1` hollow-node neural network icon on the left side of the front card.
  - **Arrow stroke weight encodes load:** Use a thick solid red arrow (`stroke-width="5.5"`, e.g., `Heavy queries`) to show overload, a thin muted gray arrow (`stroke-width="1.0–1.1"`, e.g., `Light queries`) to show negligible residual load, and `2.0px` orthogonal arrows for normal flow.
  - Leave at least `16px` horizontal padding inside every node box; never cram >45 characters into a narrow `<220px` card.
  - Keep arrows straight orthogonal/horizontal with explicit `<marker>` arrowheads (`marker-end="url(#arrow-...)"`).
  - **Use ASCII XML entities for symbols** (`&#183;` for `·`, `&#215;` for `×`, `&#8211;` for `–`, `&#8594;` for `→`, `&#8226;` for `•`, `&#10003;` for `✓`) inside SVGs so Chrome never renders encoding replacement glyphs.
  - Always inspect the rendered PNG with the `Read` tool after running `scripts/render_svg.sh`.

- **Reusable SVG Assets Library (`assets/` — ALWAYS pick up verbatim):**
  Before authoring any diagram, read the relevant `.svg` files from `.cursor/skills/write-case-study/assets/` and copy their `<g id="...">` definitions verbatim into `<defs>` so every diagram across the portfolio shares identical iconography:
  1. **Queue / Kafka Topic (`assets/queue_kafka_topic.svg`, `<g id="kafka-topic">`):** Horizontal mint-green cylinder (`#86EFAC`, right cap `#BBF7D0`, stroke `#0F766E`) with **two crisp white envelope icons** (`#FFFFFF`, stroke `#0F172A`). Reference with `<use href="#kafka-topic" x="X" y="Y"/>` so every topic in a diagram has pixel-identical dimensions; place `Kafka Topic` (`#0F766E`, bold) + short topic name (`#475569`) directly underneath.
  2. **Overloaded Database Badge (`assets/badge_db_overload_gauge.svg`, `<g id="db-overload-gauge">`):** Red speedometer gauge (thick needle pegged right) + warning triangle. **Transparent outside, opaque `#FFFFFF` inside closed shapes** so it perches cleanly on the top-right corner of an overloaded DB cylinder with no rectangular halo.
  3. **Slow / Timed-Out Service Badge (`assets/badge_service_timeout_clock.svg`, `<g id="service-timeout-clock">`):** Red clock + warning triangle. **Transparent outside, opaque `#FFFFFF` inside closed shapes** so it perches cleanly on the top-right corner of slow/timed-out BEFORE stacked worker cards.
  4. **ML Neural Network Icon (`assets/icon_neural_network.svg`, `<g id="ml-neural-net">`):** `2-3-1` hollow-node neural network (edges behind nodes; never a `2-1-2` X-shape). Match stroke/fill to the card color (`#047857`/`#ECFDF5` green, `#B91C1C`/`#FFFFFF` red, `#1D4ED8`/`#EFF6FF` blue) and place on the left of ML worker cards.

- **Standard Database & Before-Topology rules (MANDATORY):**
  - Represent databases as a **clean vertical 3D cylinder** (top ellipse + vertical body + bottom arc, **no** middle ridge line), never a flat rectangle.
  - **Always draw real system architecture topology in BEFORE, never a storytelling box chain** (e.g., place the shared DB cylinder top-center with `db-overload-gauge`, hammer it straight up from the focus service with a thick solid red arrow labeled `Heavy queries`, and flank it with dimmed `opacity="0.42"` bystander services sending dashed red arrows to the same DB — all stacked worker cards carrying `service-timeout-clock`).

---

## 4. Public Anonymization Checklist

Before finalizing any file or diagram, replace employer-specific identifiers with generic equivalents:

| Avoid (Internal / Private) | Use Instead (Public / Generic) |
| :--- | :--- |
| Company / employer name (unless explicitly approved) | "the company", "our consumer fintech platform", or omit |
| Internal platform / feature store / ML framework codenames | "our shared Spark streaming platform", "our online feature store (Feast/Redis)", "the async ML service" |
| Internal model / table / pillar acronyms | "the onboarding account-detection model", "the core underwriting stream", "a neighboring AI platform pillar" |
| Incident keys, Jira/Linear IDs, PR numbers (`INC-123`, `#593`) | "five merged database incidents", "a shared platform fix", "a companion Terraform IAM change" |
| Internal repo names & Slack channels | "the backend Ruby on Rails monolith", "shared streaming library", "cross-team coordination" |
| Coworker names | "platform engineers", "another tech lead", "the owning pillar lead" |

Run `Grep` across all new/edited files in `case-studies/` and `case-studies.md` for employer names, codenames, incident prefixes (`INC-`), PR `#` references, and coworker names before completing the task.

---

## 5. Standard Distributed-Systems Terminology Guardrails

Staff/Principal engineers who read systems blogs daily immediately notice coined or non-standard terms. Audit every draft against this table before finalizing:

| Avoid (Made-Up / Internal / Consultant-y) | Use Instead (Canonical Systems Term) |
| :--- | :--- |
| `async emission skew` / `async lag between streams` | `cross-stream race condition` / `race condition between the two streams` |
| `single-write atomicity` | `atomic write` / `writing the full feature vector atomically` / `single-writer ownership` |
| `trigger barriers` | `trigger logic` / `emission triggers` |
| `evaluation skips` | `skipped predictions` |
| `End-to-End Tail Attribution` / `tail lag` / `tail` | `End-to-End Latency Attribution` / `latency outliers` / `bottlenecks` (never use the word `tail`) |
| `duplicated state cost` / `permanent lock-in` | `duplicate infrastructure costs` / `maintaining two pipelines long-term` |
| `joining our stream with shared features` | `reading both streams' feature views at inference` |
| `I forced a priority trade-off` / `I pushed our engineer` / `PM refused` | `we aligned on priorities` / `I proposed ... with our engineer` / `PM pushed back on` |
| `breached 6s` / `~1.5% of users, p99 not p95` | `breached the SLA` / `rare outliers outside our SLA` |
| `Audited Hybrid Streaming` | `Isolated Hybrid Streaming` |
| `Bounded Duplication` | `Controlled Duplication` |
| `v2 exit ramp` | `consolidation path` |
| `Multi-window webhook sequencing` | `Multi-stage webhook delivery` |
| `backend watchdog` | `backend timeout job` |
| `cross-system boundaries` | `system boundaries` / `changes across system boundaries` / `cross-service contracts` |
