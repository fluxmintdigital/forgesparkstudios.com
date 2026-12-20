---
layout: default
title: Things
description: Canonical ForgeSpark Products, shown with their current commercial states.
permalink: /things/
mode: bench
page_class: things-index
---
<div class="things-page">
  <section class="page-intro section-wrap">
    <p class="eyebrow">ForgeSpark Products</p>
    <h1>Things</h1>
    <p class="lede">Product identity stays here. Purchase terms belong to verified Offers.</p>
  </section>

  {% assign chaweiner_artifact = site.data.artifacts | where: "id", "FS-ART-COCO-CHAWEINER-GRAPHIC" | first %}
  {% assign art_asset_edge = site.data.relationships | where: "source", chaweiner_artifact.id | where: "type", "uses_asset" | first %}
  {% assign art_asset = site.data.assets | where: "id", art_asset_edge.target | first %}
  {% if chaweiner_artifact and art_asset %}
  <section class="things-source section-wrap" aria-labelledby="things-source-title">
    <img src="{{ art_asset.path | relative_url }}" alt="{{ art_asset.alt_text | escape }}" loading="lazy">
    <div><p class="eyebrow">Related Artifact</p><h2 id="things-source-title">{{ chaweiner_artifact.title }}</h2><p>Approved artwork connected to the Products below. This image is the creative source, not a product mockup.</p><a class="text-link" href="{{ '/characters/coco/' | relative_url }}#{{ chaweiner_artifact.id | slugify }}">Explore Coco’s related work</a></div>
  </section>
  {% endif %}

  <section class="things-grid section-wrap" aria-label="Canonical ForgeSpark Products">
    {% for product in site.data.products %}
      {% assign product_edge = site.data.relationships | where: "type", "commercialized_as" | where: "target", product.id | first %}
      {% assign artifact = site.data.artifacts | where: "id", product_edge.source | first %}
      {% assign property_edge = site.data.relationships | where: "type", "belongs_to_property" | where: "source", artifact.id | first %}
      {% assign character = site.data.properties | where: "id", property_edge.target | first %}
      <article class="thing-card" id="{{ product.id }}">
        <p class="eyebrow">{{ product.product_type | capitalize }}</p>
        <h2>{{ product.name }}</h2>
        <p>Canonical Product connected to <a href="{{ '/characters/' | append: character.slug | append: '/' | relative_url }}">{{ character.name }}</a> and the Artifact <a href="{{ '/characters/' | append: character.slug | append: '/' | relative_url }}#{{ artifact.id | slugify }}">{{ artifact.title }}</a>.</p>
        <div class="thing-card__state"><span class="state-label">Product state</span><strong>{{ product.state }}</strong></div>
        {% assign product_offers = site.data.offers | where: "product_id", product.id %}
        {% if product_offers.size > 0 %}
          <p class="offer-note">A verified Offer is recorded.</p>
        {% else %}
          <p class="offer-note">No purchase Offer is currently recorded.</p>
        {% endif %}
      </article>
    {% endfor %}
  </section>
</div>
