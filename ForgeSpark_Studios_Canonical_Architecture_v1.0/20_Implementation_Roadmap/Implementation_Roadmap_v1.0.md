# ForgeSpark Studios — Canonical Architecture v1.0

**Package status:** CANONICAL FREEZE CANDIDATE  
**Consolidated:** 2026-11-02  
**Governing principle:** Lower layers implement higher layers; they do not silently redefine them.


## Governing rule

> **Build dependencies before surfaces. Build real objects before decorative completeness.**

V1 proves one coherent system can represent Studio identity, Character Properties, creative Artifacts, Products, external Offers, typed relationships, editorial work, and a responsive branded public experience.

## Milestones

### 0 — Canonical package
Required before implementation: governing docs, terminology, brand refs/masters, Decision Log, Manifest, Codex Handoff, Acceptance Criteria. No code before the implementation authorization boundary.

### 1 — Repository foundation
Astro/TypeScript/Git/test/lint/format/environment/Cloudflare preview+production configuration. Gate: local/typecheck/tests/build/preview pass; no secrets.

### 2 — Brand tokens
Implement colors, typography roles, spacing/grid, surfaces, motion/reduced-motion, and approved logo variants. Build an internal design-system proof page.

### 3 — Canonical schemas
Implement first-class schemas for Property/Character, Artifact, Product, Asset, Channel, Manifestation, Relationship; subordinate Offer/Edition/Variant as needed. Defer unused Experiment/Line/Collection/Release/Campaign/Signal persistence.

### 4 — Relationship engine
Validate source/target/type/direction/duplicates and prove `Character → Artifact → Product → Manifestation → Channel` traversal without duplicated truth.

### 5 — Real seed data
ForgeSpark Studio + Coco/Izzy/Kiwi + Coco Artifact/five Products/Spring Manifestations/Offers + approved brand/source Assets. No fake production filler.

### 6 — Shared shell
Header/navigation/mobile nav/footer/metadata/layout/dark-light modes/focus/404. Only populated nav sections appear.

### 7 — Character surfaces
Character index/detail driven by relationships. Gate: Coco page derives Products/Artifact from graph data.

### 8 — Things/Product surfaces
Things index + Product page + external Offer/checkout. Spring stays behind commerce abstraction. Provider migration should not redesign Product pages.

### 9 — Sparks/editorial
Sparks index + long/short Artifact templates + share + related-object rails. Public entries are Artifacts, not internal Spark records.

### 10 — Homepage
Only after real object pages work. Curate hero/current/Sparks/Characters/Things and Watch/Experiment only if real.

### 11 — Watch, conditional
Activate only when meaningful media exists. ForgeSpark context/relationships, not YouTube feed mirroring.

### 12 — Experiments, conditional
Activate only when a public-worthy Experiment exists.

### 13 — Search, conditional
Add Pagefind when catalog size justifies it. Public-only indexing; type labels; usable no-results state.

### 14 — Contact/newsletter, as justified
Minimal fields, server validation, bot protection, privacy, success/error states. Newsletter only when recurring value exists.

### 15 — Analytics
Instrument explicit questions/events, not broad surveillance.

### 16 — SEO/structured discovery
Canonical URLs, sitemap, robots, OG/social previews, truthful structured data.

### 17 — Accessibility
Whole-system WCAG 2.2 AA-oriented review.

### 18 — Performance
JS/image/font/embed/layout-shift/mobile review. Decorative spectacle must justify cost.

### 19 — Security/operations
Secrets, CSP/headers, validation, dependency review, domain, backup, rollback, environment separation.

### 20 — Commerce qualification
Manual verification of every active Product/Offer/variant/URL/price/availability.

### 21 — Rights/compliance qualification
Current rights, privacy, tax, platform, AI, sponsorship, affiliate, provider terms.

### 22 — Responsive visual qualification
Narrow mobile, large mobile, tablet, desktop, wide desktop.

### 23 — Critical browser paths
Home→Character; Character→Product; Product→external purchase; Home→Spark; Spark→Character; Search/Contact/Watch paths when present.

### 24 — Release candidate
All blockers cleared; debt documented.

### 25 — Production launch
Final preview → explicit human authorization → production deploy → post-deploy verification → observation.

## Expansion triggers

Watch/Experiments activate after real content. Direct checkout only when external checkout materially limits economics/control/customer experience and tax/payment/fraud/support/security are reconciled. Accounts only when they unlock durable value. Runtime DB only for real dynamic state. Internal dashboard only when operational decision friction justifies it.

## Automation maturity

Observe → Propose → Prepare → Low-Risk Execute → controlled autonomous operations after evidence/monitoring/rollback. Good early automation: resizing, crops, metadata checks, broken links, Offer freshness, analytics summaries, validation. Poor early automation: final release, canon, sponsorship, rights/licensing, price strategy, major ad spend.

## Codex work unit

Every substantive milestone gets Objective, Background, Canonical References, Authorized Scope, Allowed Files/Systems, Prohibited Changes, Required Implementation, Validation, Acceptance Criteria, Deliverables, Stop Conditions.

> **Build the skeleton before the skin. Prove the objects before the homepage. Use real data before fake completeness. Add complexity only when reality demands it. Let every milestone leave ForgeSpark more coherent than it found it.**
