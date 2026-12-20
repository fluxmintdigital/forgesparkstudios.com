---
layout: default
title: ForgeSpark Studios
description: "ForgeSpark Studios makes things worth passing around: characters, creative work, and thoughtfully developed Products."
permalink: /
mode: forge
page_class: home
---
<div class="home-page">
  <section class="home-hero section-wrap">
    <div class="home-hero__copy">
      <p class="eyebrow">Chemistry. Chaos. Invention. Mischief.</p>
      <h1>We make things <span>worth passing around.</span></h1>
      <p class="lede">A creative and commercial Studio for curious ideas, distinct Characters, and useful weirdness.</p>
      <div class="hero-actions"><a class="button button--primary" href="{{ '/characters/' | relative_url }}">Meet the Characters</a><a class="button button--outline" href="{{ '/things/' | relative_url }}">Explore Things</a></div>
    </div>
    <div class="home-hero__mark" aria-hidden="true"><span class="orbit orbit--one"></span><span class="orbit orbit--two"></span><span class="spark-dot spark-dot--one"></span><span class="spark-dot spark-dot--two"></span></div>
  </section>

  <section class="home-feature section-wrap" aria-labelledby="home-feature-title">
    {% assign coco_artifact = site.data.artifacts | where: "id", "FS-ART-COCO-CHAWEINER-GRAPHIC" | first %}
    {% assign artwork_edge = site.data.relationships | where: "source", coco_artifact.id | where: "type", "uses_asset" | first %}
    {% assign artwork = site.data.assets | where: "id", artwork_edge.target | first %}
    {% assign coco = site.data.properties | where: "id", "FS-PROP-COCO" | first %}
    {% if coco_artifact and artwork and coco %}
    <div class="home-feature__image"><img src="{{ artwork.path | relative_url }}" alt="{{ artwork.alt_text | escape }}" loading="lazy"></div>
    <div class="home-feature__copy"><p class="eyebrow">An approved Coco Artifact</p><h2 id="home-feature-title">{{ coco_artifact.title }}</h2><p>One real piece of ForgeSpark work, connected to Coco and five canonical Products currently marked Planned.</p><a class="text-link" href="{{ '/characters/coco/' | relative_url }}">Follow the relationships <span aria-hidden="true">↗</span></a></div>
    {% endif %}
  </section>

  <section class="home-explore section-wrap" aria-label="Explore ForgeSpark">
    <a class="explore-card explore-card--light" href="{{ '/characters/' | relative_url }}"><span class="eyebrow">Properties</span><h2>Characters</h2><p>Coco, Izzy, Kiwi, Freya, and Lucky.</p><span class="card-arrow">Meet them <span aria-hidden="true">↗</span></span></a>
    <a class="explore-card explore-card--accent" href="{{ '/things/' | relative_url }}"><span class="eyebrow">Canonical Products</span><h2>Things</h2><p>Explore the Product identities and their current recorded states.</p><span class="card-arrow">See Things <span aria-hidden="true">↗</span></span></a>
    <a class="explore-card explore-card--quiet" href="{{ '/studio/' | relative_url }}"><span class="eyebrow">The Studio</span><h2>Studio</h2><p>What ForgeSpark is and how it approaches the work.</p><span class="card-arrow">About ForgeSpark <span aria-hidden="true">↗</span></span></a>
  </section>
</div>
