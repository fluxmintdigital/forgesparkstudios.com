---
layout: default
title: Things
description: Canonical ForgeSpark Products, shown with their current commercial states and relationships to approved creative work.
permalink: /things/
mode: bench
page_class: things-index
---
<div class="things-page">
  <section class="page-intro section-wrap"><p class="eyebrow">ForgeSpark Products</p><h1>Things</h1><p class="lede">These are canonical Product identities, connected to creative work and Characters. Purchase terms belong to verified Offers.</p></section>
  {% assign chaweiner_artifact = site.data.artifacts | where: 'id', 'FS-ART-COCO-CHAWEINER-GRAPHIC' | first %}
  {% if chaweiner_artifact %}<section class="things-source section-wrap" aria-labelledby="things-source-title"><div><p class="eyebrow">Artifact · Source creative work</p><h2 id="things-source-title">{{ chaweiner_artifact.title }}</h2><p>Explore the approved artwork, its relationship to Coco, and the canonical Products connected to this creative work.</p><a class="text-link" href="{{ '/characters/coco/' | relative_url }}#{{ chaweiner_artifact.id | slugify }}">Explore the Chaweiner work with Coco</a></div></section>{% endif %}
  <section class="things-grid section-wrap" aria-label="Canonical ForgeSpark Products">{% for product in site.data.products %}{% include thing-card.html product=product %}{% endfor %}</section>
</div>
