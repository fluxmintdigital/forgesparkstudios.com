---
layout: default
title: Sparks | ForgeSpark Studios
description: "Explore approved ForgeSpark Artifact works grouped by Coco, Izzy, Kiwi, Freya, and Lucky."
permalink: /sparks/
mode: bench
page_class: sparks-index
---
<div class="sparks-page">
  <header class="page-intro section-wrap"><p class="eyebrow">Creative work · Artifacts</p><h1>Sparks</h1><p class="lede">Approved creative works, grouped by the Character Properties they belong to.</p></header>
  <div class="spark-collections section-wrap">{% assign characters = site.data.properties | where: 'type', 'Character' %}{% for property in characters %}{% include spark-collection.html property=property %}{% endfor %}</div>
</div>
