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
  <section class="things-artifact section-wrap" aria-label="Featured source creative work">{% include artifact-feature.html artifact_id='FS-ART-COCO-CHAWEINER-GRAPHIC' %}</section>
  <section class="things-grid section-wrap" aria-label="Canonical ForgeSpark Products">{% for product in site.data.products %}{% include thing-card.html product=product show_art=false %}{% endfor %}</section>
</div>
