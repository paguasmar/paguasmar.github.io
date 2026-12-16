---
name: write-case-study
description: Create, update, and verify anonymized technical case studies for Pedro Aguas Marques's personal engineering portfolio (paguasmar.github.io), including primary-source fact-checking, Jekyll formatting, 2x retina architecture/data diagrams, and index card updates. Use when writing, rewriting, or adding a case study, engineering story, or portfolio article in paguasmar.github.io.
---

# Write Portfolio Case Study

Workflow for drafting high-signal, anonymized Staff/Senior engineering case studies in `paguasmar.github.io` (`datanautical.com`).

## Workflow Checklist

Copy and track every step before finishing:

```
Case Study Progress:
- [ ] Step 1: Verify the REAL problem & metrics from primary sources
- [ ] Step 2: Decide scope (1 post vs. 2-part series)
- [ ] Step 3: Draft `case-studies/<slug>.md` using portfolio structure
- [ ] Step 4: Create & visually inspect 2x retina PNG diagrams
- [ ] Step 5: Update `index.md` index card & cross-links
- [ ] Step 6: Run mandatory anonymization & accuracy audit
```

---

## Step 1: Verify the Real Problem First (Never Guess)

Do **not** draft `## The Problem` from a single metric or high-level summary. Weak problem statements miss *why* leadership cared.

1. **Check primary sources before writing** (when available): Slack incident threads, Notion timelines/RFCs/post-mortems, GitHub PRs, and Obsidian career notes.
2. **Capture the full blast radius**, especially:
   - **Shared infrastructure / noisy-neighbor impact** (e.g., degrading *other* teams' services, shared DB saturation, WAL/replica lag, background queue backups).
   - **Direct service pain** (p95/p99 latency, HTTP timeouts, errors, why the service was disabled or blocked from scaling).
   - **Why naive fixes failed** (e.g., cutting batch sizes multiplied job counts; re-enabling caused recurrence in hours).
   - **Business/OKR stakes** (LTV lever, revenue, customer impact, team hours).
3. **Only cite verified, strictly truthful numbers.** Never estimate, extrapolate, or invent metrics—and never cite an inflated upper-bound funnel % as if the system addresses all of it. Isolate the exact addressable cohort from primary sources; when the truthful percentage sounds small, prefer concrete addressable volume (e.g., `~40K blocked signups/month` rather than `~7.5–10%`). If a key number is missing, check primary sources or ask the user.

---

## Step 2: Scope, Series Split & Hard Character Budgets

Existing portfolio case studies are crisp **3–4 minute reads** (`4,500–6,500` visible characters / `~750–950` words excluding Appendix). **Never write walls of text or unnecessary background context.**

Enforce these **hard per-section visible character budgets** (derived directly from the 4 original portfolio case studies; never exceed a cap by more than ~10%):

- **TL;DR:** `340–460 chars` (originals: 337–353)
- **Intro (after `---`):** `250–310 chars` (~40–50 words)
- **The Problem:** `≤ 800 chars` (originals: 348–787)
- **The Solution + Challenges / Implementation (combined):** `≤ 3,500 chars` (`Solution ≤ 1,100` + `Challenges ≤ 2,300`; originals: 2,416–4,353)
- **The Results (table + Business Impact):** `≤ 1,000 chars` (originals: 286–1,059)
- **Key Learnings (3 bullets + cross-link + CTA):** `≤ 450 chars` (originals: 214–428)
- **MAIN TOTAL (excluding Appendix):** **`4,500–6,500 chars` (~750–950 words)**
- **Appendix (optional):** `≤ 1,900 chars` (original `scaled-ml-infra`: 1,882)

If a project has two distinct acts (e.g., **real-time serving architecture** vs. **historical backfill at scale**), split into **Part 1 of 2** and **Part 2 of 2** and cross-link both at the bottom right above the CTA.

---

## Step 3: Draft the Case Study (`case-studies/<slug>.md`)

Follow the exact template in [reference.md](reference.md). Enforce these editorial standards:

- **Voice:** First-person (`I built...`, `Here is how I...`), direct, pragmatic, blameless. Write for hiring managers and Staff/Principal engineers—zero agency, consultancy, or promotional tone.
- **Zero em-dashes (`—`) anywhere in case study prose:** Never use `—` to join clauses. Separate ideas into crisp sentences with periods, or use commas/parentheses where natural. Also verify with `Grep` that zero `—` characters appear in any new or edited case study before finishing.
- **No AI-style `Label:` lead-ins anywhere in the case study:** Never start any bullet point or paragraph with a mini-heading followed by a colon (e.g., ❌ `- **Degrading other services:** ...`, ❌ `- Inference: **<270ms p95**`, ❌ `**Workflow note:** ...`), and avoid `**Bold mini-heading** — ...` bullets. Write every bullet directly as a natural phrase or sentence (e.g., ✅ `- **<270ms p95** inference latency (down from 28s)`, ✅ `- It degraded other services by consuming **>50% of replica DB time**...`). Only the top-level TL;DR labels (`**Problem**:`, `**Solution**:`, `**Impact**:`) use colons.
- **Use universal engineering terms in prose, no unmotivated tech name-dropping:** Say `23K production errors` instead of `23K Sentry errors`, `background queues` instead of `Sidekiq`, etc. Never headline or name-drop a specific technology (`RocksDB`, `Feast`, etc.) in the title, subtitle, intro, TL;DR, or main narrative unless the article actually explains how that specific tool caused or solved a problem—otherwise keep it exclusively in tags and `Appendix C: Tech Stack`.
- **Ultra-short TL;DR (strict rule):** Readers scan the TL;DR in 3 seconds—never pack incident history or metric ranges into it.
  - **Problem:** **One short sentence** (~10–25 words). Lead with the core architectural/business pain and at most **one** headline number (e.g., `28s p95`, never ranges like `7–44s` or `215–660s`, and leave details like *"shut off twice"* for `## The Problem`).
  - **Solution:** Either 1 short sentence or **3 short bullets** (≤10 words each). Skip domain-specific table/entity names (`transactions`, `account`) and secondary micro-timings (`~5ms`)—save those for `## The Solution`.
  - **Impact:** **3–4 scannable bullets** using a single clean headline value per metric with matching before/after units (e.g., `0` down from `~180K/day`, never mixing counts with `% DB time`). Save ranges and breakdowns for `## The Results` and `## Appendix`.
- **Short 1-paragraph intro (strict ~250–310 chars):** Right after the TL;DR `---`, write **one single paragraph** (2–3 sentences, ~40–50 words, **250–310 characters**—actually measure character length!). Pattern: `[1 sentence of customer-facing business action + stakes]. [1 sentence of system pain]. Here's how I [outcome].`
  - **Use active product/business verbs, never passive internal ones:** Say what the product actually *does* for users or revenue (e.g., *"prompts ~40K blocked signups/month to link missing accounts and qualify for a $300M+ ARR product"*). Avoid passive verbs like *"flag"*, *"score"*, or *"label"*—they make the project sound like an internal dashboard nobody acts on.
  - Put any Part 1/Part 2 cross-links at the bottom above the CTA, not in the intro.
- **Lead with explicit trade-offs, not a feature catalog (Staff-level `## The Solution`):**
  - Every bullet in `## The Solution` must frame **both sides of the trade-off** — what was deliberately accepted or given up (extra compute cost, bounded duplication, small residual DB reads) vs. what higher-stakes risk or cost it avoided (blast radius on revenue-critical ML services, cross-stream race conditions, weeks of premature engineering). Never write a flat `X instead of Y` feature description without the concrete cost/risk tension.
  - **Show observability through outcomes, don't spend a generic `## The Solution` bullet on it:** Never lead `## The Solution` with *"we built dashboards/telemetry"*—it reads like a senior checklist item. Prefer weaving monitoring directly into pragmatic trade-offs (e.g., *"kept indexed `SELECT`s monitored with a fallback to stream"*) and proving observability rigor through concrete catches in `## The Real Engineering Challenges`. If a standalone observability bullet is truly warranted, put it last and frame the Staff-level cross-team boundary decision.
  - **Never narrate what the architecture diagram already shows:** Every bullet in `## The Solution` must add non-obvious trade-off reasoning that isn't visible from the boxes and arrows alone. If the diagram already shows `Sync → Async over Kafka`, don't burn a bullet restating *"moved to async Kafka and retired legacy pods."*
  - **Stay at Staff systems-design altitude (no insider micro-details in `## The Solution`):** Focus on system boundaries, failure domains, and **reversible architecture** (e.g., keeping an isolated fork's trigger semantics, schemas, and optimizations aligned with the core pipeline so it merges cleanly later). Save micro-implementation details (exact feature/counter counts, KB/user state math) for `## The Real Engineering Challenges` or `## Appendix`.
  - **Abstract away product data models — lead with architectural boundaries:** Readers don't need to learn your employer's internal entity model (e.g., *transactions vs. connected accounts*). Use industry-agnostic terms like **`records`** (not fintech-specific *transactions* or vague *activity*), keep those exact labels synchronized between prose and architecture diagrams (e.g., `Signup user records`), and translate data splits into universal systems terms (e.g., *"a few features on a different event lifecycle that couldn't share the main stream's trigger"*).
  - **Use standard, plain-spoken distributed-systems terminology (never invent terms or sound academic):** Staff/Principal readers spot made-up jargon immediately, and you should never publish an academic/formal-methods term you wouldn't say out loud in an interview (say `cross-service contracts`, not `cross-service invariants`). Always use canonical, everyday systems engineering terms (`cross-stream race condition`, `atomic write`, `single-writer ownership`, `end-to-end latency attribution`, `skipped predictions`, `trigger logic`, `consolidation path`) instead of coined mashups (`async emission skew`, `single-write atomicity`, `trigger barriers`, `tail attribution`, `evaluation skips`, `v2 exit ramp`). See Section 5 of [reference.md](reference.md).
  - **Cold-reader test (zero unintroduced prerequisites, domain nouns, internal stage names, acronyms, or shifting terms):** Read every sentence as a Staff/Principal engineer encountering the project for the first time. Never assume the reader knows your internal data model or pipeline stage names (e.g., *"enrichment"* when the post only introduced *feature computation*), never allude to an unintroduced dependency (e.g., *"avoiding cross-stream joins"*), never drop unexplained acronyms (e.g., *"premature CDC work"*), and use **consistent terminology** across sections (never say *"background queues"* in Problem and *"backend queues"* in Solution). Every architectural constraint must make sense cold on its own terms.
  - **Narrative tension & momentum (every paragraph when natural):** Open subsections and paragraphs with a crisp complication or twist (*"Tuning Spark streaming and Kafka cut stream lag 14×, yet end-to-end p95 still breached our 6s SLA"*, *"With limited capacity left in the quarter and another time-sensitive project I was leading..."*) so the reader wants to see how you solved it. Cut obvious truisms (*"The data changed the conversation immediately"*), secondary side threads that don't advance the core story, unintroduced project names (*"the 4M-user backfill"* before Part 2 → *"another time-sensitive project I was leading"*), and alternatives that sound careless or make company culture look toxic (*"Instead of sinking another sprint into zero-ROI tuning"*). Keep component names (`Backend Service`, `Async ML Service`) synchronized with the architecture diagram verbatim.
  - **Make the judgment for the reader — cut unanchored numbers in prose (KEEP business-stakes anchors, sanity-check ratios):** Never dump raw counts, metrics, or decimal splits (`275 slow users`, `4,896 signups`, `~10K/day`, `~5ms p95`, `47.6%`) into narrative prose where the reader has to stop and ask *"is that high or low?"*. Make the judgment for them in relative or business terms (*"drove almost half of all SLA breaches, nearly double the next largest cause"*, *"hit our OKR with significant margin"*), and reserve exact figures for the **Results table** and **Appendix**. Never strip high-signal business-stakes anchors like `$300M+ ARR` when framing blast radius. Sanity-check tiny capacity percentages (e.g., `<0.15% cluster` for `50 MB` accidentally signals over-provisioning; say `zero added pods/RAM` instead) and avoid quoting unexplained sub-100% baselines like `95% → 51%` when *"dropped nearly in half"* makes the regression clear.
- **Show real production challenges (at Staff altitude, thesis-driven headings, ≤635 chars per story body, no stack-trace noise):** Rank candidate stories by Staff-level signal and keep the **3–4 highest-signal stories** (each body **≤635 visible chars**): cross-team architectural pushback and alignment without authority, managing up on capacity/priorities, honest end-to-end observability over flattering local metrics, low-ego cost discipline, or platform-wide fixes. Never spend a `###` on an AI-agent babysitting bug when real stakeholder negotiations exist in primary sources (Slack, RFCs, DMs). Write sharp, thesis-driven `###` headings (never generic QA headings like `Catching Silent Production Failures Beyond Unit Tests`) and **never use the word `tail`** anywhere in headings or prose. Use a **collaborative Staff tone** that shows influence rather than attrition—never write *"I forced a priority trade-off"* or *"refused"* (write *"we aligned on priorities"*, *"pushed back on"*), and make personal capacity constraints explicit (*"despite my limited capacity"*). Don't force readers to recall earlier targets (`"breached the SLA"` / `"beat the SLA"`, not `"breached 6s"`) or decode multi-metric soup (`"confirmed evictions were rare outliers outside our SLA"`, not `"~1.5% of users, p99 not p95"`). Ensure **strict cold-reader causality** within every story: introduce a secondary cause before discussing another team's pushback on it, avoid overloaded verbs (`"reading both streams' feature views at inference"`, never `"joining our stream with shared features"` in a stream-merge story), and translate raw Slack quotes into clear universal terms (`"duplicate infrastructure costs"`, `"maintaining two pipelines long-term"`, not `"duplicated state cost"` or `"permanent lock-in"`). Strip raw tracebacks, config flags, and internal runtime jargon (e.g., `IndexError 23→25`, `fetch.max.wait.ms=10`, `empty buckets`, `no-op mkdirs override`), and name the **real operational consequence** rather than a bare mechanism. Lead with the systemic failure mechanism, org-wide leverage, and verified outcome.
- **AI coding workflow note (only when relevant, ≤260 chars):** Include one tight 2-sentence paragraph (no `Workflow note:` label prefix, zero hype) showing **Staff-level AI governance and ownership**—never write *"I delegated boilerplate"* (sounds hands-off) or passive *"across scoped tickets"* (sounds like someone else broke down the work). Make explicit that *you* designed the architecture and decomposed the tickets, orchestrated agents in parallel like mid-level engineers, and cite a concrete example where you caught an agent error (e.g., confusing ML latency with end-to-end SLA). Optionally add at most **one** crisp inline parenthetical in `## The Real Engineering Challenges` (e.g., `(as an AI agent suggested)`) when vetoing a concrete architectural smell; avoid mentioning AI more than twice per post.
- **Check baseline provenance in every Results table (one clean value per cell):** Never put mid-migration v1 numbers (e.g., an untuned Spark stream's `31.45s` lag or initial streaming E2E's `~40s`) under a `Legacy` column header if the legacy system didn't even have that component or metric, and never cram two competing baseline numbers into one cell (`30s timeouts; ~40 s initial stream`). Use `Before` / `After` headers and one crisp, honest baseline per row (e.g., `~28 s (legacy Postgres)`, `Disabled (HTTP timeouts)`, `31.45 s (untuned stream)`) so no interviewer can poke a factual hole in the table.
- **Staff-altitude `## Key Learnings` ("Would a Junior say this?" filter):** Every bullet in `## Key Learnings` must reflect Staff-level judgment on architecture, reversible trade-offs, cross-functional prioritization/delegation, or AI governance—never generic software-engineering truisms (*"verify in production"*, *"tests don't catch everything"*, *"blameless data accelerates fixes"*). If a bullet wouldn't resonate with a Principal Engineer, rewrite it or cut it.
- **No promotional CTAs:** Never add consulting hooks, `Contact Us` buttons, or Calendly links. End main content cleanly after `## Key Learnings` (and any Part 1/Part 2 cross-link) before `---` / `## Appendix`.
- **Jekyll quirks & hero title limits:**
  - Keep frontmatter `title:` short (**≤55 chars**, ~2–3 hero lines) and `subtitle:` under **≤65 chars** (1 line). Beautiful-Jekyll renders hero titles very large, so longer titles wrap into 5–6 lines and push the TL;DR below the fold.
  - Quote `title:` and `share-title:` in YAML frontmatter whenever they contain `:` or `<`.
  - `assets/css/custom.css` hides `<hr>` (`hr { display: none !important; }`) and automatically styles dark-mode tables and code blocks.

---

## Step 4: Create & Visually Inspect Diagrams

Beautiful-Jekyll does **not** render Mermaid natively, and ASCII diagrams look unprofessional. Use crisp **2× retina PNGs** stored in `imgs/case-studies/<slug>/`.

1. **Every visual must earn its viewport at Staff altitude (1–2 visuals max, never a quota):**
   - Architecture diagram (flagship visual): clean, minimalist **Before (red)** vs. **After (green)** topology using universally recognizable, tech-agnostic service/pipeline names (`Streaming Feature Pipeline`, `Async ML Service`, `Backend Service`), stacked worker cards for all services and pipelines, and arrow weights/icons instead of text walls inside boxes.
   - Optional second visual (only when it reinforces Staff-level signal): e.g., an architectural trade-off or scale/coverage topology. Never burn a full-width chart on a narrow debug or log query whose numbers fit in one sentence + an Appendix table—that visually demotes the story to mid-level investigation instead of systems design and cross-functional leadership.
2. **Author clean SVG** using the light-canvas palette, layout rules, and **reusable SVG assets** saved under `assets/` (`queue_kafka_topic.svg`, `badge_db_overload_gauge.svg`, `badge_service_timeout_clock.svg`, `icon_neural_network.svg`) — see [reference.md](reference.md). Always pick up those saved SVG primitives verbatim via `<defs>` + `<use>` rather than redrawing them from scratch.
3. **Render to 2× retina PNG** using the bundled script (note: `*.py` is gitignored in this repo, so use bash):
   ```bash
   .cursor/skills/write-case-study/scripts/render_svg.sh /tmp/diagram.svg imgs/case-studies/<slug>/diagram.png 1024 560
   ```
   Keep temporary `.svg`/`.html` scratch files in `/tmp/` so the repo stays clean.
4. **MANDATORY visual check:** Open **every** generated PNG with the `Read` tool and verify:
   - Zero clipped text, zero box overflow, zero overlapping arrows or labels.
   - All numbers in the diagram match the markdown text **100%**.
   - Zero leaked internal names in diagram labels.
   - If anything looks cramped or misaligned, fix the SVG, re-render, and re-read until clean.
5. Reference images in markdown with root-relative paths: `![Descriptive alt text](/imgs/case-studies/<slug>/<file>.png)`.

---

## Step 5: Update Index & Cross-Links

1. Add a new glassmorphism card at the top of `index.md` using the card template in [reference.md](reference.md).
   - Alternate badge colors across neighboring cards (`var(--accent-cyan); color: #000;` vs. `var(--accent-blue); color: #FFF;`).
   - HTML-escape `<`, `>`, and `&` (`&lt;`, `&gt;`, `&amp;`) inside card titles and descriptions.
2. If updating a title or writing a multi-part series, synchronize the title and link across `index.md` and all sibling studies.

---

## Step 6: Mandatory Anonymization & Verification Gate

`paguasmar.github.io` is a **public repository**. Before finishing, run an anonymization check across all created/edited markdown files (and verify any diagram source text):

- Strip all employer/client names (unless Pedro explicitly confirms a past client is public), internal platform/tool codenames, internal model/service acronyms, Slack channel names, incident/ticket IDs (`INC-*`, Jira/Linear keys), PR numbers, internal repo names, and coworker names.
- Replace with clear generic industry equivalents (see mapping examples in [reference.md](reference.md)).
- Verify with `Grep` that zero internal terms and zero em-dashes (`—`) appear in `case-studies/<slug>.md` or `case-studies.md`.
- **Mandatory Staff terminology audit:** Re-read the full draft specifically hunting for made-up or consultant-y terms (Section 5 of [reference.md](reference.md)) and replace every one with canonical distributed-systems terminology.
- **Mandatory character-budget check:** Measure visible characters per `##` section (stripping frontmatter, comments, image markdown, and link URLs) and confirm every section obeys the Step 2 caps before presenting the draft.
- Present a concise summary of verified facts used, files updated, per-section character counts, and embed the generated PNG(s) inline in chat so Pedro can review them immediately.

## Additional Resources

- Full markdown template, `case-studies.md` card HTML, SVG design palette, diagram rules, and anonymization checklist: [reference.md](reference.md)
- Reusable SVG diagram icons & badges: [assets/queue_kafka_topic.svg](assets/queue_kafka_topic.svg), [assets/badge_db_overload_gauge.svg](assets/badge_db_overload_gauge.svg), [assets/badge_service_timeout_clock.svg](assets/badge_service_timeout_clock.svg), [assets/icon_neural_network.svg](assets/icon_neural_network.svg)
- Headless Chrome 2× PNG renderer: [scripts/render_svg.sh](scripts/render_svg.sh)
