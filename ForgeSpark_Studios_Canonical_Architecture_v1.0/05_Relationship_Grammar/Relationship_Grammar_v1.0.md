# ForgeSpark Studios — Canonical Architecture v1.0

**Package status:** CANONICAL FREEZE CANDIDATE  
**Consolidated:** 2026-11-02  
**Governing principle:** Lower layers implement higher layers; they do not silently redefine them.


## Governing rule

Relationships are typed, directional assertions:

```text
SOURCE → RELATIONSHIP TYPE → TARGET
```

A relationship may also carry scope, provenance, effective dates, evidence, confidence, notes, visibility, and authorization.

## Families and vocabulary

**Origin & Derivation:** originated_from, derived_from, adapted_from, inspired_by, references.  
**Identity & Membership:** features, belongs_to_property, belongs_to_line, included_in_collection.  
**Representation:** manifestation_of, uses_asset, depicts.  
**Commercialization:** commercialized_as, variant_of, edition_of.  
**Release & Distribution:** released_in, distributed_through.  
**Campaign:** part_of_campaign, promotes.  
**Experiment & Evidence:** tested_by, generated_signal.  
**Ownership & Rights:** created_by, owned_by, licensed_from, licensed_to, commissioned_from.  
**Commercial Influence:** sponsored_by, affiliate_of, advertises, paid_placement_for.  
**Collaboration:** collaborates_with, contributed_to, produced_for.  
**Version/Succession:** supersedes, forked_from, merged_into, continues.  
**Editorial:** responds_to, contrasts_with, companion_to.  
**Cross-System:** originated_in, cross_pollinated_with.  
**AI provenance where useful:** ai_assisted_by, generated_with, transformed_with.

## Semantics do not entail adjacent semantics

`sponsored_by` does not imply `owned_by`; `references` does not imply `derived_from`; `generated_signal` does not imply causation. Ownership does not automatically imply all usage rights. AI tool involvement does not make the tool the author.

## Confidence and visibility

Internal confidence may use Confirmed, Probable, Candidate, Disputed, Unknown. Visibility may be Public, Internal, Restricted, Confidential. Authority to assert relationships matters: analytics may observe correlation but cannot assert causation; an AI assistant may propose a relationship but not silently establish licensing or canon.

## Graph discipline

Do not create relationships merely from folder proximity, tags, algorithmic adjacency, chronology, or UI grouping. Prefer a smaller graph of real semantic edges. Inverse presentation should usually be derived instead of storing duplicate assertions.

## Sponsorship scope

Commercial influence should contaminate only the scope actually covered by the relationship. A sponsored Artifact does not automatically make the whole Property or Studio sponsored.

## Historical closure

When a relationship ends, prefer effective-date closure over deleting historical truth when history remains meaningful.
