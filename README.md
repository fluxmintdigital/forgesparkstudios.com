# ForgeSpark Studios website foundation

This repository uses the GitHub Pages native Jekyll build from `main` at the repository root. No custom Actions workflow is required. The root `CNAME` sets the intended custom domain.

## Local development

```sh
bundle install
bundle exec jekyll serve
```

Build with `bundle exec jekyll build`. Canonical records live in `_data`; source-controlled approved production derivatives live in `assets/images`. The architecture package remains the source of truth and is excluded from the public build.

The public content model keeps Property, Artifact, Product, Asset, Channel, Manifestation, and Relationship identities distinct. Offers are subordinate to Products. Add only approved, evidenced records; do not treat filenames or routes as canonical IDs.
