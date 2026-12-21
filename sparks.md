---
layout: default
title: Sparks | ForgeSpark Studios
description: "Explore five approved ForgeSpark Artifact works connected to Coco, Izzy, Kiwi, Freya, and Lucky."
permalink: /sparks/
mode: bench
page_class: sparks-index
---
<div class="sparks-page">
  <header class="page-intro section-wrap"><p class="eyebrow">Creative work · Artifacts</p><h1>Sparks</h1><p class="lede">Approved creative works connected to the ForgeSpark Characters.</p></header>
  <section class="sparks-grid section-wrap" aria-label="Approved Spark Artifacts">
    {% assign sparks = site.data.artifacts | where: 'form', 'meme' | where: 'visibility', 'public' %}
    {% for artifact in sparks %}{% include spark-card.html artifact=artifact %}{% endfor %}
  </section>
</div>
