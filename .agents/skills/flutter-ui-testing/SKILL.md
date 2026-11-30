---
name: flutter-ui-testing
description: Implement token-driven Flutter UI widgets/screens and verify with flutter analyze and widget/golden tests.
---
# Flutter UI Implementation & Widget/Golden Testing

1. Centralize all colors, gradients, shadows, radii, spacing, and typography in `lib/theme/` (`ThemeExtension` + `ColorScheme` + `TextTheme`). Zero hard-coded hex colors or magic sizes in screens.
2. Build reusable components in `lib/widgets/` with `Semantics` labels, `48dp` minimum touch targets, RTL-aware `EdgeInsetsDirectional` / `AlignmentDirectional`, and `MediaQuery.disableAnimationsOf(context)` support.
3. Run `flutter analyze` (must be 0 issues) and `flutter test` after every screen/component change; update widget tests to match v3 UI.
