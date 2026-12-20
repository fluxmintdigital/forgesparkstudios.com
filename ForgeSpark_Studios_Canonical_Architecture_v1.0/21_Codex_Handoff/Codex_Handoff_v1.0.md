# ForgeSpark Studios — Canonical Architecture v1.0

**Package status:** CANONICAL FREEZE CANDIDATE  
**Consolidated:** 2026-11-02  
**Governing principle:** Lower layers implement higher layers; they do not silently redefine them.


## Governing principle

> **Implement the contract. Escalate the contradiction. Do not silently redesign the architecture.**

Codex is a software/implementation/test/documentation agent. It may discover better technical methods; it may not silently alter ForgeSpark purpose, ontology, Property canon, brand identity, commercial policy, rights policy, audience ethics, or authority boundaries.

## Required reading

Read START_HERE, Master Architecture, Constitution, Ontology, State/Relationship Grammar, Brand, Website IA, Technical Architecture, Reconciliation, Launch/Governance, Roadmap, this Handoff, Acceptance Criteria. Consult domain docs as needed.

## Source-of-truth order

Constitution → Master Architecture → Reconciliation → specific canonical architecture → approved amendment → Roadmap → milestone Work Order → existing code.

## Authority ceiling / normal judgment

Codex may choose ordinary internal implementation details (function names, component decomposition, test configuration, CSS mechanics) when compatible with canonical contracts. It must stop when decisions affect identity, state/relationship meaning, public IA, brand direction, rights/compliance policy, or authority.

## Work Order template

```text
TITLE
OBJECTIVE
BACKGROUND
CANONICAL REFERENCES
AUTHORIZED SCOPE
ALLOWED FILES / SYSTEMS
PROHIBITED CHANGES
REQUIRED IMPLEMENTATION
VALIDATION
ACCEPTANCE CRITERIA
EXPECTED DELIVERABLES
STOP CONDITIONS
```

## Stop conditions

Stop rather than improvise when canonical docs materially conflict; required Assets are missing; provider reality contradicts assumptions; a feature requires a new ontology concept; compliance conflicts with planned flow; identity cannot be represented without violating ontology; destructive migration would erase history; or acceptance criteria cannot be met inside authorized scope.

Suggested stop report: STOPPED; Issue; Affected contract; Why cannot safely continue; Evidence; Smallest decision required; options if useful; exact production changes already made.

## Semantic rules

- Stable ForgeSpark IDs never become provider IDs.
- Slugs are mutable locators, not identity.
- Relationships reference IDs and use canonical vocabulary.
- Character is a Property subtype, not duplicate identity.
- Public Sparks render Artifacts, not internal Spark records.
- Product is independent of price/provider/listing.
- Offer is subordinate by default.
- Manifestation never silently becomes canonical Artifact/Product.
- Web exports never overwrite only master Assets.
- State dimensions remain separate.

## Brand / mobile / accessibility

Preserve the supplied brand system; adapt only for accessibility, legibility, performance, and responsive needs. Mobile is a deliberate composition. Target WCAG 2.2 AA. Reduced-motion mode must preserve content/function.

## Complexity rules

Repository-backed content first; no external CMS without authorization. No D1 merely to hold canonical editorial content. No R2 until storage needs justify it. Keep external providers behind adapters. Instrument analytics only for named evidence questions. Collect minimal personal data. Never commit secrets.

## Tests/evidence

Every milestone includes tests proportional to risk. Report Build, Typecheck, Tests, Schema validation, Relationship validation, Accessibility, Browser paths, Preview deployment, Known debt, Unauthorized changes. Distinguish pass/skip/not-run/blocked.

## Delivery determination

Use PASS / PASS WITH DOCUMENTED DEBT / PARTIAL / STOPPED / FAILED. `IMPLEMENTATION COMPLETE` only when Work Order acceptance criteria are actually satisfied.

## Scope drift

Summarize production files, content/data, configuration, and dependency changes. Adjacent cleanup may be proposed but not silently included if scope expands. Later milestones preserve already-qualified behavior unless explicitly authorized to change it.

## Content/commercial authority

Codex may create test fixtures but not invent final public Character biographies, Product claims, pricing, sponsor relationships, or canon unless explicitly authorized. Analytics may summarize Signal but not silently convert it into strategic conclusions.

## Launch

Codex may prepare a production release; explicit human authorization remains required to launch. Flag broken build/data/nav/purchase paths, exposed secrets, severe security/accessibility/mobile failures, material rights/disclosure issues, and no rollback as blockers.

> **Do not optimize away the architecture. Do not implement future complexity before present need. Do not confuse provider convenience with canonical identity. Do not hide uncertainty in code. Build the smallest system that proves the contract, test it, preserve the evidence, and stop at the boundary when reality requires a new decision.**
