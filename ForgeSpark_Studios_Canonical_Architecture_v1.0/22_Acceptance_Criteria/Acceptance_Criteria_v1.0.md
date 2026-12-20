# ForgeSpark Studios — Canonical Architecture v1.0

**Package status:** CANONICAL FREEZE CANDIDATE  
**Consolidated:** 2026-11-02  
**Governing principle:** Lower layers implement higher layers; they do not silently redefine them.


## Qualification outcomes

PASS; PASS WITH DOCUMENTED DEBT; PARTIAL; STOPPED; FAILED. Evidence may include builds, tests, schemas, relationship validation, browser/a11y tests, responsive review, provider verification, commerce checks, performance/security results, compliance review, and human approval.

## Release layers

Architecture → Data → Relationships → Content → Design → Responsive → Accessibility → Commerce → Search/Discovery → Analytics → Performance → Security → Operations → Compliance → Launch.

## Core pass criteria

### Architecture
Canonical IDs provider-independent; Character remains Property subtype; Product distinct from Offer/Manifestation; public Sparks ≠ internal Spark; canonical relationships/states preserved; no unauthorized ontology/IA/brand changes.

### Schema/data
Required object schemas validate; invalid states/references/duplicate IDs fail; zero invalid production records.

### Relationships
Source/target/type/direction valid; core Character→Artifact→Product→Manifestation→Channel traversal works.

### Seed data
Real ForgeSpark Studio, Coco, Izzy, Kiwi, Coco Artifact/five Products, Spring Channel/Manifestations/Offers, brand Assets. No fake filler.

### Character continuity
Approved imagery; defining features preserved; AI does not genericize subject; related objects derive from graph.

### Products/Offers
Accurate identity/title/description/images/state; valid current Offer; working purchase destination; fulfillment accurate; every active Offer manually verified before launch.

### Sparks/Watch/Experiments
Only finished public-worthy Artifacts; Watch/Experiments launch only when real material exists. Claims/disclosures/rights proportionate and accurate.

### Homepage/navigation
Home proves Identity + Activity + Discovery using real objects; curated, no empty modules, mobile deliberate. Primary nav clear, keyboard usable, populated only.

### Search
If enabled: public-only, typed results, keyboard usable, no private/draft leakage.

### Brand
Preserve mark/palette/type roles/controlled energy. Human review confirms ForgeSpark feel without purple saturation, fake-lab clutter, or Character flattening.

### Accessibility
WCAG 2.2 AA-oriented: keyboard, focus, semantics, contrast, labels, alt text, captions, reduced motion, targets, reflow. No severe core failure.

### Performance
No disproportionate JS/image/font/embed/animation cost. Static content should not hydrate without need.

### SEO
Correct title/description/canonical/OG/social preview/indexability; truthful structured data; sitemap excludes private/draft.

### Analytics
Named questions; intended events fire once; unnecessary tracking absent; canonical IDs remain ForgeSpark-owned; six dimensions remain separate.

### Security
No secrets; scoped credentials; server validation; deliberate CSP/headers; dependencies reviewed; preview/prod separation; rollback.

### Domain/backups/docs
Domain/TLS/hostname/MFA/renewal/DNS documented; Git/canonical content/brand+Character+Product masters recoverable; repository docs accurately describe implementation.

## Critical browser paths

Home→Character; Character→Product; Product→external purchase; Home→Spark; Spark→Character. Add Search→Result, Contact→Success, Watch→Character→Thing when applicable.

## Launch blocker matrix

Unauthorized semantic change; invalid production record; broken public relationship; broken/misleading purchase path; material unresolved rights issue; required disclosure absent; exposed secret/severe vulnerability; core accessibility/mobile failure; domain/TLS failure; no rollback; materially misleading public claim.

## Debt

Noncritical animation/search/archive/spacing/analytics polish may ship when documented with ID, issue, consequence, severity, reason deferred, affected surface, recommended action.

## Qualification receipt

Every Release Candidate records revision/deployment/date and PASS/DEBT status for architecture, schema, relationships, content, responsive, accessibility, commerce, performance, security, compliance (with verification date), browser paths, debt, blockers, final determination.

## Expansion regression

Provider migration must leave Product ID unchanged; slug migration leaves canonical ID unchanged and redirects where appropriate; adding a Character Artifact should update relationship-driven views without unrelated manual lists; adding a Product should automatically appear in relevant relationship views.

## Final qualification question

> **If ForgeSpark suddenly received meaningful attention tomorrow, would this implementation preserve the Studio's identity, allow people to discover and buy what exists, survive increased scrutiny, and give us enough trustworthy evidence to decide what to do next?**

> **Do not ask whether the site looks finished. Ask whether the promises are proved. Preserve the evidence. Separate blockers from debt. Qualify the system that exists—not the one we hope exists.**
