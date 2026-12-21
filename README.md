# ForgeSpark Studios website foundation

This repository uses the GitHub Pages native Jekyll build from `main` at the repository root. No custom Actions workflow is required. The root `CNAME` sets the intended custom domain.

## Local development

```sh
bundle install
bundle exec jekyll serve
```

Build with `bundle exec jekyll build`. Canonical records live in `_data`; source-controlled approved production derivatives live in `assets/images`. The architecture package remains the source of truth and is excluded from the public build.

The public content model keeps Property, Artifact, Product, Asset, Channel, Manifestation, and Relationship identities distinct. Offers are subordinate to Products. Add only approved, evidenced records; do not treat filenames or routes as canonical IDs.

## Analytics

The optional Cloudflare Web Analytics beacon is configured at `_data/site.yml` under `analytics.cloudflare_web_analytics_token`. Leave the value empty to emit no analytics code. A token is available from the Cloudflare Web Analytics site setup for `forgesparkstudios.com`; the shared include emits it only for a production Jekyll build using the canonical production URL. Do not put visitor data or personal identifiers in this configuration.

When enabled, the setup uses Cloudflare's aggregate page and performance reporting only. Custom events are not implemented. If first-party events are considered later, review provider support and privacy implications first. Candidate interactions to measure are Spark → Character, Spark → Thing, Character → Spark, and Thing detail engagement; outbound Offer/purchase clicks should be considered only after real Offers exist. Any future event should use canonical object IDs or stable route identifiers and must not include visitor identifiers, names, email addresses, form content, or message text.
