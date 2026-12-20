# ForgeSpark Studios — Canonical Architecture v1.0

**Package status:** CANONICAL FREEZE CANDIDATE  
**Consolidated:** 2026-11-02  
**Governing principle:** Lower layers implement higher layers; they do not silently redefine them.


## Status: IMPLEMENTATION BASELINE layered under canonical technical principles

> **Static where possible. Dynamic where necessary. Canonical everywhere.**

## Presumptive v1 stack

- Astro + TypeScript
- Cloudflare Workers hosting/runtime
- repository-backed structured content via Astro Content Collections
- Markdown/MDX for editorial bodies; YAML/JSON for structured records
- CSS custom properties/component-scoped CSS for design system
- Pagefind for static search when justified
- Plausible for privacy-oriented analytics
- Spring as current external commerce provider
- Cloudflare R2 when large-object storage becomes necessary
- Cloudflare D1 when real runtime relational state becomes necessary
- Git source control / GitHub or equivalent remote

Exact versions/provider behavior are current external facts and must be reverified at implementation.

## Why static-first

Current ForgeSpark objects are deliberately created/edited/released and read far more often than written. Prerender public pages where possible; add runtime behavior only for forms, future accounts, direct commerce, live inventory, interactive applications, or other real dynamic needs.

## Repository as initial canonical registry

Version-controlled structured files provide history, reviewability, deterministic builds, Codex-friendly contracts, and easy rollback without prematurely building an admin CMS. Future remote CMS/database loaders may replace storage without changing object meaning.

## Suggested content layout

```text
src/
  content/
    artifacts/
    properties/
    products/
    collections/
    lines/
    experiments/
    releases/
  data/
    relationships/
    channels/
    site/
  assets/
    brand/
    characters/
    artifacts/
    products/
  components/
  layouts/
  pages/
  styles/
  lib/
```

Exact directories may be refined.

## IDs and schemas

Use stable provider-independent IDs such as `FS-ART-000001`, `FS-PROP-000001`, `FS-PROD-000001`, `FS-REL-000001`. Slugs are mutable public locators. Common records should expose type/title/slug/summary/visibility/states/timestamps/hero relationships; specialized schemas add type-specific fields.

Character remains a Property subtype, not a duplicate identity.

## Relationship graph

Relationships reference IDs. Build validation must fail on missing source/target, unknown relationship type, invalid state vocabulary, duplicate canonical IDs, and other semantic integrity failures. Derive inverse views rather than duplicating truth where practical.

## Content portability

Long-form prose in Markdown/MDX; structured records in YAML/JSON. Use MDX only when embedded components are genuinely required. Canonical meaning should not live only inside UI components.

## Media/storage

Small public web Assets may live with the application. High-resolution masters and large media should have durable backed-up storage and may later use R2. Public optimized derivatives are disposable; masters are not. Long-form video initially remains on specialized media Channels such as YouTube while ForgeSpark preserves canonical context.

## Search

Pagefind is the preferred static-first v1 path when catalog size justifies search. Index public generated HTML, label object types/metadata, and keep search behind a local abstraction so it remains replaceable.

## Analytics

Plausible is the preferred initial provider. Instrument named questions rather than everything measurable. Potential events: share, outbound_purchase, newsletter_signup, file_download, contact_submit. ForgeSpark IDs remain canonical; analytics consumes them.

## Commerce

Canonical flow: Product → Offer → external Channel → checkout. Keep Spring-specific behavior behind a local adapter/interface. Native checkout is deferred until tax/payments/fraud/order/support/security responsibilities are justified by evidence.

## Runtime data boundary

Potential authority split: Git/canonical content = creative identity/publication truth; D1 = future runtime operational state; analytics = observed behavior; commerce providers = external transaction/listing state. Never create mystery synchronization; imported data preserves source/external ID/time/transformation.

## Forms/security

Forms use server-side validation and proportionate anti-bot protection. Secrets stay outside Git. Configure deliberate security headers/CSP and least privilege. Do not “fix” CSP by permanently allowing everything.

## CSS/components

Design tokens encode Forge Black, Spark Purple, Lavender Flame, white/parchment, typography, space, radius, border, shadow/glow, motion. No Tailwind requirement. Components represent reusable semantics: SiteHeader, ObjectCard, CharacterCard, ThingCard, SparkCard, WatchCard, ExperimentCard, RelationshipRail, OfferPanel, Disclosure, etc.

## JavaScript/performance

Client JS is a cost. Hydrate only interactions that need it. Prefer CSS/browser-native motion and respect reduced motion. Use responsive optimized images, intentional video loading, appropriate font delivery, SEO metadata, sitemap, canonical URLs, truthful structured data.

## Testing/deployment

Schema tests, relationship tests, unit/integration tests, browser-path tests, accessibility checks, responsive/visual regression for high-value pages. Pipeline concept:

`INSTALL → TYPECHECK → SCHEMA VALIDATE → RELATIONSHIP VALIDATE → TEST → BUILD → SEARCH INDEX → LINK CHECK → BROWSER/A11Y SMOKE → PREVIEW → HUMAN APPROVAL → PRODUCTION → POST-DEPLOY VERIFY`

Production must have rollback.

## V1 explicit deferrals

Accounts, native cart/payment processing, onsite reviews, community forum, personalization, real-time recommender, autonomous publishing, enterprise CMS, large runtime DB, microservices, native app.

## Build order

Repository/runtime → brand tokens → schemas → relationship validator → real seed content → site shell → page contracts → Characters → Sparks → Things/Offers → Watch/Experiments if ready → Search if justified → analytics/forms → SEO/accessibility/performance/security → qualification → launch.

> **Keep canonical truth portable. Render static whenever reality allows it. Add runtime complexity only when reality demands it. Validate the graph before publishing it. Keep providers behind adapters. Preserve masters outside platforms. Build accessibility and performance into the foundation.**
