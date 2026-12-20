# ForgeSpark Studios — Canonical Architecture v1.0

**Package status:** CANONICAL FREEZE CANDIDATE  
**Consolidated:** 2026-11-02  
**Governing principle:** Lower layers implement higher layers; they do not silently redefine them.


## Governing rule

Identity belongs to the thing, not to the folder, platform, URL, marketplace, or current state. Create separate canonical identity only when independent history becomes useful.

## Root types

### Spark
Captured creative possibility. Internal. May be held, shaped, merged, declined, or realized.

### Property
Durable recurring creative identity capable of producing multiple Artifacts, Products, narratives, or relationships.

### Character
Personified subtype of Property. A Character is not a second canonical identity alongside its Property identity.

### Artifact
Completed creative object with independent identity. Examples: article, graphic, video, game, book, software utility, photograph, prototype.

### Product
Object offered commercially. Commercial state is separate from creative identity.

### Asset
Production/source resource used to create or represent another object. Roles may include Source, Working, Generated, Master, Manufacturing, Distribution, Preview.

### Manifestation
Channel-specific presentation/instantiation of a canonical object: YouTube upload, Spring listing, TikTok cut, social crop.

### Channel
Distribution, commerce, communication, media, or discovery environment.

### Release
Publication event connecting object(s), Channel(s), time, and approved Manifestations.

### Experiment
Bounded intentional attempt to reduce decision-relevant uncertainty.

### Campaign
Coordinated temporary release/promotion initiative.

### Relationship
Typed directional connection among canonical objects.

### Signal
Observed evidence sufficiently meaningful to preserve for later interpretation/decision.

### Line
Durable family/grouping with continuing identity. Public “Series” generally maps here unless it later becomes a Property.

### Collection
Curated contextual grouping; membership may change without altering member identities.

## Subordinate/conditional concepts

### Offer
Commercial terms through a Channel: price, currency, availability, purchase destination, relevant conditions. Subordinate by default.

### Edition
Meaningfully historical/coexisting version when independent history matters.

### Variant
Controlled alternative such as size, color, crop, thumbnail, platform edit. Subordinate by default.

### Surface
Presentation context; architectural concept, not required identity.

### Archive
State/history, not a mandatory object.

### Prototype
Artifact role before commercial Product identity.

## Public/internal vocabulary collision

Public `Sparks` is an editorial surface normally containing Artifacts. It is not the internal Spark object collection.

## Stable identifiers

First-class objects receive provider-independent internal IDs. IDs survive slug, Channel, filename, and provider changes. External IDs remain locators, not canonical identity.

## Promotion test

Promote a subordinate item into first-class identity when independent history, relationships, evolution, release, reference, evidence, commercial significance, or ambiguity makes that identity genuinely useful. Avoid ontological explosion.

## Minimal practical v1

Implement strongly: Property/Character, Artifact, Product, Asset, Relationship, Channel, Manifestation, Offer. Support Release/Experiment/Collection/Line only when real data requires them. Campaign and persistent Signal infrastructure may wait.
