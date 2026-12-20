# ForgeSpark Studios — Canonical Architecture v1.0

**Package status:** CANONICAL FREEZE CANDIDATE  
**Consolidated:** 2026-11-02  
**Governing principle:** Lower layers implement higher layers; they do not silently redefine them.


## Purpose

ForgeSparkStudios.com is the canonical public home of Studio identity and relationships. It should make ForgeSpark legible enough to explore without reproducing every internal record or replacing specialized media/commerce providers.

> **Make the shortest path to the visitor's real objective obvious, while preserving enough depth for discovery.**

## Six roles

Orientation, Discovery, Canonical identity, Commerce bridge, Media bridge, Archive/continuity.

## Threshold experience

A first visitor should feel: **Something is happening here → This is weird, but intentional → What else have they made?**

## Target public IA

```text
Sparks
Watch
Things
Characters
Experiments
Studio
```

Only populated sections appear at launch.

### Sparks
Public editorial/discovery surface. Entries are normally Artifacts, not internal Spark records.

### Watch
Audiovisual Artifacts organized by ForgeSpark meaning, not a YouTube-feed mirror.

### Things
Discovery for obtainable Products/objects: merch, books, calendars, downloads, software, games, inventions. `Buy`/`Shop` is transaction, not the primary ontology.

### Characters
Curated Property gravity wells (Coco, Izzy, Kiwi initially), combining best Artifacts, Products, Watch, and other genuine relationships.

### Experiments
Selected public experiments/prototypes/builds. Not every internal Experiment belongs publicly.

### Studio
What ForgeSpark is, principles, founder/creator context, contact, collaborations, ads/sponsorship, licensing/press as content grows.

## Homepage

Home answers: What is ForgeSpark? What is happening now? What is worth seeing next? Separate permanent Studio identity from current campaign/Character. Candidate structure: header; hero; current ignition; selected Sparks; Watch if ready; Characters; selected Things; Experiment if ready; short Studio signal; footer.

Home is curated, not newest-first and not the entire catalog.

## Mobile

Mobile is a deliberate composition, not desktop collapsed vertically. The wide banner requires a separate mobile threshold composition. Prioritize readable display type, strong image crops, one-hand navigation, clear Product actions, fast media.

## Page families

Home; Spark/Editorial Artifact; Watch/Media Artifact; Thing/Product; Character/Property; Experiment; Collection; Line/Series where earned; Studio/informational; Search/discovery.

## Relationship-driven discovery

Related modules should derive from real relationships: Izzy video → more Izzy / related Products; Kiwi calendar → Meet Kiwi / calendar shoot; Spark → resulting Thing. Prefer this to generic recommendation algorithms.

## Graph vs tree

Navigation may be hierarchical, but canonical objects form a graph. Routes are locators, not identity. Breadcrumbs show one useful context rather than claiming one exclusive parent.

## Commerce

External checkout is acceptable. Product pages belong to ForgeSpark identity; purchase may route to Spring/Etsy/future provider. No fake urgency. Native cart/accounts/reviews remain deferred until justified.

## Search/discovery

Search becomes useful as the graph grows and should label object types. Browsing remains equally important: New, Characters, Things, Watch, Sparks, Experiments, Collections when meaningful. A future optional “Show Me Something Weird”/random discovery surface fits the brand.

## Performance/accessibility

Priority: content → interaction → imagery → atmosphere → decorative effects. Use responsive media, intentional embeds, reduced motion, keyboard navigation, proper headings/landmarks, alt text, captions, focus visibility, and reasonable touch targets.

## CMS consequence

The future content system manages canonical objects/relationships rather than unrelated free-form pages. Home placement is presentation state, not identity.

## Candidate route map

```text
/
├── sparks/[artifact]
├── watch/[artifact]
├── things/[product]
├── characters/[character]
├── experiments/[experiment]
├── studio/
├── search/
└── legal/
```

Exact routes remain implementation details; semantic identity must survive route changes.

> **Own the home. Show what is happening. Make the work easy to enter. Let relationships create discovery. Keep commerce clear but contextual. Let Characters become gravity wells without swallowing the Studio. Adapt deliberately to mobile. Build the website as a view over ForgeSpark—not as the definition of ForgeSpark.**
