---
layout: default
title: Characters
description: "Meet the ForgeSpark Character Properties: Coco, Izzy, Kiwi, Freya, and Lucky."
permalink: /characters/
mode: forge
page_class: characters-index
---
<section class="page-intro section-wrap"><p class="eyebrow">ForgeSpark Properties</p><h1>Characters</h1><p class="lede">Recurring ForgeSpark Properties with distinct signals in the work.</p></section>
<section class="character-grid section-wrap" aria-label="ForgeSpark Characters">{% for character in site.data.properties %}{% include character-card.html character=character %}{% endfor %}</section>
