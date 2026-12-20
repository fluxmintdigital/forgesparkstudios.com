# ForgeSpark Studios — Current External Guidance

**Status:** CURRENT EXTERNAL GUIDANCE — NOT CANONICAL ARCHITECTURE  
**Verified:** 2026-11-02  
**Rule:** Reverify before implementation or public reliance because external law, provider terms, versions, and platform policy can change.

## Astro

Astro's official blog published **Astro 7.4** on 2026-10-15. The v1 technical baseline should therefore verify current Astro/adapter compatibility immediately before project initialization rather than freezing a patch version into the architecture.

Source: https://astro.build/blog/astro-740/

## Pagefind

Pagefind currently generates a static search bundle after a static-site build and does not require a server-side search service. This remains compatible with the static-first ForgeSpark baseline.

Sources:
- https://pagefind.app/
- https://pagefind.app/docs/

## Plausible

Plausible currently supports custom events and custom event properties, including use cases such as button clicks, signups, outbound interactions, and other named actions. ForgeSpark should still instrument only events tied to explicit evidence questions.

Sources:
- https://plausible.io/docs/custom-event-goals
- https://plausible.io/docs/custom-props/for-custom-events

## FTC endorsements / sponsorships

FTC guidance says material relationships should be disclosed clearly and conspicuously with the endorsement itself. In video, disclosure should generally appear in the video rather than relying only on the description. Platform disclosure tools are not necessarily sufficient on their own.

Source: https://www.ftc.gov/business-guidance/resources/disclosures-101-social-media-influencers

## YouTube AI disclosure

YouTube's May 2026 guidance says disclosure is required for meaningfully altered/generated content that appears photorealistic, including realistic depictions of a real person doing/saying something they did not, altered footage of real events/places, or realistic scenes that did not occur. Minor production assistance and clearly non-realistic/fantastical material generally do not require the same disclosure under that guidance. YouTube also surfaces `Made with AI` / `How this content was made` information in applicable cases.

Sources:
- https://support.google.com/youtube/blog/424874071/updates-to-ai-content-disclosure-and-labels
- https://support.google.com/youtube/answer/15447836

## Texas Data Privacy and Security Act

The Texas Attorney General states that the Texas Data Privacy and Security Act became effective 2024-07-01 and that small businesses as defined by the federal SBA are generally exempt, except for the Act's sensitive-data sale rule. Applicability must be evaluated against ForgeSpark's actual business and data processing at launch.

Source: https://www.texasattorneygeneral.gov/consumer-protection/file-consumer-complaint/consumer-privacy-rights/texas-data-privacy-and-security-act

## Texas marketplace sales tax

The Texas Comptroller currently states that a Texas seller selling through a marketplace provider that collects/remits Texas sales tax still generally needs an active Texas sales/use tax permit and timely returns; marketplace sales reporting depends on provider certification. ForgeSpark must verify its own seller status, provider role, and filing duties before relying on a marketplace's tax collection behavior.

Sources:
- https://comptroller.texas.gov/taxes/sales/marketplace-providers-sellers.php
- https://comptroller.texas.gov/taxes/sales/remote-sellers-marketplace-faq.php

## General rule

Do not convert this file into permanent architecture. When implementation depends on external facts, update or replace this dated guidance file and record the verification date.
