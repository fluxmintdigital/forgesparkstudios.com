# ForgeSpark Studios Typography Contract v1.0

## Status

**CANONICAL IMPLEMENTATION CONTRACT**

## Governing Pair

### Anton

Role:

**Display / impact / ForgeSpark voice**

Use for:

- H1 hero statements
- major section titles
- Character names
- strong Product titles
- short labels requiring visual force
- large numeric or promotional statements

Canonical weight:

**400**

Anton should generally appear in uppercase or short high-impact phrases.

Do not use Anton for:

- paragraphs
- long descriptions
- forms
- legal text
- dense navigation
- accessibility-critical small copy

---

### Montserrat

Role:

**Working / reading / interface typeface**

Use for:

- body copy
- navigation
- buttons
- metadata
- Product details
- Character descriptions
- forms
- captions
- Experiment content
- editorial utility text

Primary weights:

- 400 — regular body
- 500 — emphasis / metadata
- 600 — navigation / controls
- 700 — strong interface emphasis

Use 800/900 sparingly.

---

## Font Stack

```css
--font-display:
  "Anton",
  "Arial Narrow",
  "Helvetica Neue Condensed",
  sans-serif;

--font-body:
  "Montserrat",
  "Avenir Next",
  "Segoe UI",
  "Helvetica Neue",
  Arial,
  sans-serif;
```

---

## Recommended Web Delivery

Prefer self-hosted WOFF2 assets sourced during implementation from an official upstream or trusted font distribution.

Do not depend on a third-party font request at runtime unless a later implementation decision specifically justifies it.

Recommended files conceptually:

```text
anton-latin-400-normal.woff2

montserrat-latin-variable-normal.woff2
montserrat-latin-variable-italic.woff2
```

Exact upstream filenames may differ.

Codex should preserve the associated OFL license notice in the implementation repository where required.

---

## Loading Strategy

Preload only the font resource that materially affects above-the-fold rendering.

Likely:

- Anton regular
- Montserrat normal variable

Use:

```css
font-display: swap;
```

Avoid loading numerous static Montserrat weights if one qualified variable font serves the same purpose.

---

## Type Scale — Desktop Baseline

### Hero Display

Anton

Approximately:

`clamp(3.5rem, 7vw, 7.5rem)`

Tight line-height:

`0.90–1.00`

---

### Page H1

Anton

`clamp(2.75rem, 5vw, 5rem)`

---

### H2

Anton or Montserrat 700 depending on context.

`clamp(2rem, 3.5vw, 3.5rem)`

Use Anton when the heading is expressive.

Use Montserrat when the heading primarily organizes information.

---

### H3

Montserrat 700

Approximately:

`1.4–1.8rem`

---

### Body

Montserrat 400

Desktop target:

`1rem–1.125rem`

Recommended line height:

`1.55–1.7`

---

### Small / Metadata

Montserrat 500–600

Do not reduce important text merely to fit the composition.

---

## Mobile Typography

Mobile should preserve hierarchy rather than desktop measurements.

Hero copy may wrap intentionally.

Avoid:

- ultra-wide single-line Anton headings
- artificially tiny body text
- excessive letter spacing

Minimum normal body target:

approximately `16px`.

---

## Letter Spacing

Anton:

generally neutral to slightly positive.

Do not aggressively spread large display text.

Montserrat uppercase labels may use moderate positive tracking.

Body text remains near normal tracking.

---

## Case

ForgeSpark may use uppercase Anton extensively for visual identity.

Do not uppercase long-form body copy.

---

## Color

Typography follows the Brand Contract:

### Forge Mode

Primary text:

White

Secondary:

soft white / neutral gray

Accent:

Lavender Flame / Spark Purple

### Bench Mode

Primary:

Forge Black

Secondary:

charcoal

Accent:

Spark Purple

Purple should communicate emphasis and orientation, not replace readable text indiscriminately.

---

## Readability Rule

If brand styling conflicts with readability:

**readability wins.**

---

## Character Pages

Character names may use Anton prominently.

Supporting personality text remains Montserrat.

Do not introduce a different font family for every Character.

Character personality should emerge from imagery, copy, composition, and accent treatment—not typography fragmentation.

---

## Editorial / Sparks

Long-form reading should be predominantly Montserrat.

Anton should establish:

- title
- major breaks
- short callouts

It should not dominate the reading experience.

---

## Product / Things

Product titles may use Anton.

Prices, variants, shipping information, descriptions, controls, and purchase actions use Montserrat.

Commercial clarity outranks decorative typography.

---

## Accessibility

Typography must survive:

- browser zoom
- mobile reflow
- user font scaling
- fallback-font loading
- high contrast needs

Never encode meaning purely through typeface.

---

## Fallback Qualification

The site must remain usable before custom fonts load.

Font substitution may alter character but may not destroy:

- layout
- navigation
- controls
- content access

---

## Canonical Rule

> **Anton creates the spark. Montserrat carries the information.**

Use Anton for identity and impact.

Use Montserrat for everything people actually need to read.
