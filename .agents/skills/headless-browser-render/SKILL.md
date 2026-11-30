---
name: headless-browser-render
description: Render HTML design pages and states to PNG screenshots at mobile viewports (360x800, 390x844) using Playwright/Chromium.
---
# Headless-Browser Rendering (Playwright/Chromium)

1. Load unpacked HTML files via `file:///` in Playwright Chromium (`sync_playwright`).
2. Capture at `360x800` and `390x844` (`device_scale_factor=2` or `3` for crispness, or `1` for 1:1 dp comparison).
3. Test and capture states if present: light/dark (`[data-theme]`, `.dark`, or `prefers-color-scheme`), LTR/RTL (`dir="rtl"`), collapsed/expanded accordions, modals, and scrollable full-page vs viewport shots.
4. Save outputs to `docs/screenshots/v3/reference/<screen>_<viewport>_<mode>.png`.
