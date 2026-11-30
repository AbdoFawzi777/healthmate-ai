---
name: svg-to-flutter
description: Convert HTML inline SVGs and icons into Flutter CustomPainter classes or bundled flutter_svg assets.
---
# SVG / Icon Conversion to Flutter

1. Extract inline `<svg>` elements from the unpacked HTML pages.
2. For simple geometric icons/illustrations/gauges, convert paths/gradients to `CustomPainter` or use `flutter_svg` with bundled `assets/icons/*.svg` (never network assets).
3. Ensure `CustomPainter` respects `Directionality.of(context)` when directional, and uses theme tokens rather than hard-coded colors.
