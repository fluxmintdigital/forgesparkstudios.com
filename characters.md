---
layout: default
title: Characters
description: "Meet the ForgeSpark Character Properties: Coco, Izzy, Kiwi, Freya, and Lucky."
permalink: /characters/
mode: forge
page_class: characters-index
---
<section class="page-intro section-wrap">
  <p class="eyebrow">ForgeSpark Properties</p>
  <h1>Characters</h1>
  <p class="lede">Five distinct personalities, each kept fully themselves.</p>
</section>
<section class="character-grid section-wrap" aria-label="ForgeSpark Characters">
  {% for character in site.data.properties %}
  {% assign hero_edges = site.data.relationships | where: "type", "depicts" | where: "target", character.id %}
  <article class="character-card">
    <a class="character-card__link" href="{{ '/characters/' | append: character.slug | append: '/' | relative_url }}" aria-label="Meet {{ character.name }}, {{ character.identity }}">
      <div class="character-card__image">
        {% for edge in hero_edges %}{% assign asset = site.data.assets | where: "id", edge.source | first %}{% if asset.role == 'approved-website-character-presentation' %}<img src="{{ asset.path | relative_url }}" alt="" loading="lazy" width="720" height="720">{% endif %}{% endfor %}
      </div>
      <div class="character-card__body"><h2>{{ character.name }}</h2><p>{{ character.identity }}</p><span class="card-arrow">Meet {{ character.name }} <span aria-hidden="true">↗</span></span></div>
    </a>
  </article>
  {% endfor %}
</section>
