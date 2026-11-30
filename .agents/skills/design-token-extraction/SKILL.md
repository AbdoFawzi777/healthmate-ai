---
name: design-token-extraction
description: Extract CSS custom properties, colors, gradients, shadows, radii, spacing, and typography tokens from HTML/CSS design files.
---
# HTML/CSS Design-Token Extraction

1. Never dump large (>200KB) HTML files into context. Strip base64 URIs or unpack `__bundler/manifest` scripts first using Python (`json`, `base64`, `gzip`).
2. Extract `<style>` blocks, `:root` / `[data-theme="dark"]` CSS variables, and computed styles of key elements via Playwright `getComputedStyle`.
3. Record exact hex/rgba colors, linear/radial gradients, box-shadows, border-radii (`px -> dp` 1:1), padding/margins, font families, sizes, weights, line-heights, and letter-spacing into `docs/DESIGN_V3_SPEC.md`.
