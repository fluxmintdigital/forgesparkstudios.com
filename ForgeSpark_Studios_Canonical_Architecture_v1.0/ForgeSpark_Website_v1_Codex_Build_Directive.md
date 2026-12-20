# ForgeSpark Studios Website v1 — Codex Build Directive

## Authorization

**WEBSITE IMPLEMENTATION AUTHORIZED**

This directive authorizes implementation of the ForgeSpark Studios public website only.

The planning architecture, brand system, Character system, approved visual references, and production assets already exist.

Do not redesign them.

---

## Primary Objective

Build a production-quality ForgeSpark Studios v1 website that faithfully implements the supplied canonical architecture and approved assets.

The result should feel like:

> **A serious creative workshop where somebody is doing something slightly irresponsible with an excellent idea.**

ForgeSpark should feel energetic, intelligent, weird, intentional, and commercially capable without becoming a generic ecommerce store or AI-generated theme site.

---

## Governing References

Read before implementation:

1. `00_START_HERE.md`
2. `01_Master_Architecture.md`
3. Constitution
4. Canonical Ontology
5. State Grammar
6. Relationship Grammar
7. Brand / Voice / Design Architecture
8. Website Information Architecture
9. Technical Architecture
10. Implementation Roadmap
11. Acceptance Criteria

Also inspect all supplied approved asset folders.

The asset directory is implementation input.

Do not regenerate approved assets merely because an AI tool could.

---

## Approved Visual Authority

The website must inherit:

- ForgeSpark logo/emblem family
- Forge Black
- Spark Purple
- Lavender Flame
- white
- parchment/light working surfaces
- Anton display typography
- Montserrat body/interface typography
- Forge Mode
- Bench Mode
- controlled-energy visual grammar

Use the approved Family 2 website visual references as composition guidance.

Do not reproduce the discarded steampunk visual direction.

---

## Character Authority

Current Character Properties include:

- Coco — Chaweiner
- Izzy — Pomchi
- Kiwi — kitten / gray tabby
- Freya — white cat
- Lucky — Lab

Use the approved:

- source/reference imagery
- Character sheets
- website Character assets
- meme reference sheets
- approved individual memes

Real Character identity references outrank stylized generated material if they conflict.

Do not invent different markings, species, body proportions, or Character identities.

---

## Website Information Architecture

Target mature navigation:

```text
Sparks
Watch
Things
Characters
Experiments
Studio
```

Only expose sections that contain real launch content.

Do not show empty primary sections merely because they exist in the future architecture.

---

## Required V1 Public Surfaces

### Home

Purpose:

- establish ForgeSpark identity
- show current activity
- create paths into Characters, Things, and editorial work

Use approved desktop/mobile website references as guidance.

### Characters

Index plus Character detail pages.

Current Characters:

- Coco
- Izzy
- Kiwi
- Freya
- Lucky

Character pages should support:

- approved hero asset
- concise identity
- related Artifacts
- related Products
- approved memes where appropriate
- related media/editorial work

Relationships should derive from canonical records rather than duplicated page lists.

### Things

Product discovery.

Support:

- Product identity
- Character relationships
- Product image
- description
- external Offer
- purchase action
- related work

ForgeSpark owns Product identity.

External provider owns checkout execution.

### Sparks

Editorial Artifact index and detail surfaces.

Do not expose internal Spark backlog objects.

Reading surfaces should lean toward Bench Mode.

### Studio

Initially support:

- About
- Contact
- collaboration / partnership route if content exists
- licensing route if content exists

These may live beneath one Studio section.

---

## Conditional Sections

### Watch

Expose publicly only if real launch media exists.

### Experiments

Expose publicly only if a meaningful public Experiment exists.

### Search

Implement once catalog size makes it useful, or if already included in authorized v1 scope.

---

## Homepage Visual Rhythm

Preferred direction:

```text
Dark Forge Mode hero
↓
Light current-work area
↓
Dark media/energy region
↓
Light Characters / Things
↓
Dark experimental signal
↓
Quiet light Studio/footer
```

This is a rhythm, not a rigid screenshot recreation.

---

## Typography

Implement the ForgeSpark Typography Contract.

### Anton

Display only.

### Montserrat

Body/interface.

Prefer self-hosted WOFF2 resources sourced from an official upstream during implementation.

Preserve the appropriate OFL license information.

Do not package arbitrary downloaded font binaries into unrelated asset folders.

---

## Technical Direction

Use the current canonical technical baseline unless current official documentation requires a bounded adaptation:

- Astro
- TypeScript
- static-first rendering
- Cloudflare-compatible deployment
- repository-backed canonical content
- Astro Content Collections
- Pagefind when search is activated
- Plausible when analytics is activated

R2 and D1 are not required unless real implementation needs justify them.

Reverify current package versions and Astro/Cloudflare deployment guidance before installation.

---

## Canonical Data

Do not hard-code content independently into every page.

Create structured canonical records for:

- Character / Property
- Artifact
- Product
- Asset
- Channel
- Manifestation
- Relationship

Offer data may remain subordinate to Product records in v1.

---

## Stable IDs

Use provider-independent ForgeSpark IDs.

Examples:

```text
FS-PROP-COCO
FS-PROP-IZZY
FS-PROP-KIWI
FS-PROP-FREYA
FS-PROP-LUCKY
```

Final exact ID formatting should follow the canonical package.

Do not use Spring IDs, slugs, filenames, or URLs as canonical identity.

---

## Relationships

Implement typed relationships so pages can derive:

- Character → Product
- Character → Artifact
- Product → Character
- Artifact → Character
- Manifestation → Channel

Avoid manually maintaining the same relationship in several page files.

---

## Responsive Design

Desktop and mobile are separate compositions of the same architecture.

Do not merely stack desktop modules vertically.

Particularly qualify:

- homepage hero
- navigation
- Character pages
- Things
- Product pages
- editorial pages

---

## Accessibility

Target WCAG 2.2 AA.

Required:

- semantic HTML
- keyboard navigation
- visible focus
- contrast
- alt text
- form labels
- reduced-motion support
- captions where applicable
- usable touch targets
- zoom/reflow support

---

## Performance

Use Astro's static-first architecture.

Avoid unnecessary hydration.

Prioritize:

1. content
2. interaction
3. imagery
4. atmosphere
5. decorative effects

Do not let purple particles outperform the website.

---

## Animation

Motion may support:

- Reveal
- Focus
- Transition
- Return

No compulsory animation.

Respect `prefers-reduced-motion`.

---

## Commerce

Use external commerce for v1.

Do not build native checkout.

A Product should resolve conceptually:

```text
Product
→ Offer
→ Commerce adapter
→ external checkout
```

Provider-specific assumptions must not leak through the Product model.

---

## Meme Usage

Approved memes may appear:

- on Character pages
- in related Artifact sections
- in selected homepage/current-work contexts

Do not dump every meme into every Character page.

Curate.

---

## Content Rule

Use real supplied content/assets.

Do not invent:

- public Character biographies
- Product claims
- prices
- testimonials
- fake reviews
- fake activity
- placeholder blog posts

If content is absent, omit or mark the section incomplete in development.

---

## Brand Prohibitions

Do not introduce:

- steampunk workshop visuals
- generic neon cyberpunk
- gamer UI
- fake laboratory dashboards
- purple-everything saturation
- generic AI-tech imagery
- corporate SaaS styling
- ecommerce-template styling

ForgeSpark is controlled energy, not visual noise.

---

## SEO

Implement:

- canonical URLs
- metadata
- sitemap
- Open Graph
- social preview structure
- semantic content

Use truthful structured data where applicable.

---

## Analytics

If implemented:

instrument only meaningful questions.

Do not create a universal engagement score.

Preserve independent evidence dimensions:

- Reach
- Resonance
- Propagation
- Conversion
- Yield
- Persistence

---

## Security

No secrets in Git.

Use:

- environment secrets
- deliberate CSP
- security headers
- server-side form validation
- bot protection where needed
- preview/production separation

---

## Implementation Order

Build in this sequence:

```text
01 Repository/runtime foundation
02 Typography + design tokens
03 Canonical schemas
04 Relationship engine
05 Real Character/Product seed records
06 Shared site shell
07 Character surfaces
08 Things/Product surfaces
09 Sparks
10 Homepage
11 Optional Watch
12 Optional Experiments
13 Search if justified
14 Contact
15 Analytics
16 SEO
17 Accessibility/performance/security qualification
18 Release candidate
```

Do not start with a decorative homepage.

---

## Deliverables

Return:

1. completed source repository;
2. production build;
3. preview deployment if credentials allow;
4. README;
5. architecture implementation summary;
6. content-model documentation;
7. deployment documentation;
8. test results;
9. accessibility results;
10. known debt;
11. exact production files changed;
12. current dependency versions.

---

## Stop Conditions

Stop rather than improvise if:

- canonical documents materially conflict;
- a required asset is missing;
- a requested page requires a new ontology type;
- current framework/provider behavior materially contradicts architecture;
- rights/compliance ambiguity affects public release;
- implementation would require destructive semantic migration.

Report the smallest decision required.

---

## Final Acceptance Test

The website should allow a visitor to:

1. arrive and understand what ForgeSpark is;
2. see that something real is happening;
3. discover Characters;
4. explore creative Artifacts;
5. discover real Things;
6. purchase through a valid external Offer;
7. move naturally between related work;
8. use the site comfortably on mobile and desktop.

And the implementation should allow ForgeSpark to answer:

> What is this?

> Who or what does it belong to?

> What does it relate to?

> Where is it distributed?

> What can the visitor do next?

---

## Governing Build Principle

> **Do not invent ForgeSpark.  
> It has already been designed.  
> Build it faithfully, simply, responsively, and prove that it works.**
