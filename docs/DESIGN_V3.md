# HealthMate AI v3 — Design System & Implementation

> **Single Source of Truth**: `docs/design_source/HealthMate AI - App Redesign.html` (specification extracted in [DESIGN_V3_SPEC.md](DESIGN_V3_SPEC.md)).

## 1. Rationale
HealthMate AI v3 aligns the Flutter app with the HTML redesign prototype:
- **Dark-first ambient glass UI** (`#0B0D14` canvas, `#131624` featured card surface, `rgba(255,255,255,0.045)` glass cards, soft radial ambient orbs, and frosted `BackdropFilter` floating bottom navigation).
- **Editorial + numeric typography**: Bundled **Fraunces** (Regular, SemiBold, Italic) for English display headlines, **Manrope** (400–800) for UI and tabular numbers, and **IBM Plex Sans Arabic** (400–700) for full RTL Arabic support—all offline with OFL licenses in `flutter_app/assets/fonts/`.
- **Guided Multi-Step Form Wizard**: All 3 models (`Diabetes`, `Heart`, `Sleep`) use a step-by-step wizard (`Basics · Vitals · Lab values` for Diabetes/Heart; `Basics · Vitals` for Sleep since Sleep has no lab fields) with persistent values, sliders, `48dp`-hit-target steppers, tap-to-type dialogs, and cross-step validation before submission.
- **Data-honest UI**: Zero invented ML metrics, thresholds, or endpoints. Auto-save to History, Sleep-only experimental reliability (`89 train / 27 test`), and real API metrics drive the 10×10 `WaffleGrid`, `RiskGauge`, `FactorBar`s, and `StatTile`s.

---

## 2. Token Summary (Dark Mode & Derived Light Mode)

### Dark Mode (Exact HTML Tokens)
| Token | Value | Usage |
| :--- | :--- | :--- |
| `bgCanvas` | `#0B0D14` | Root scaffold & CTA foreground |
| `bgCardSolid` | `#131624` | Featured `Last check` card inner fill |
| `bgNavGlass` | `#D6141723` | Floating frosted bottom nav |
| `surfaceGlass` | `#0BFFFFFF` | Standard glass cards, banners, tabs |
| `borderSubtle` | `#17FFFFFF` | Card & nav borders |
| `textPrimary` | `#F3F1FA` | Headlines, metrics, active nav |
| `textBodyWarm` | `#E4DFF2` | Accordion bodies, recommendations |
| `textSecondary` | `#A4A9BE` | Subtitles, units, disclaimers |
| `accentLavender` | `#C9BEFF` | Headline emphasis, links, Sleep icon |
| `accentViolet` | `#9B8CFF` | Primary gradient start, slider, gauge |
| `accentPeach` | `#FFB48A` | Info icons, `Lab test`, CTA gradient end |
| `accentMint` | `#6FD8C0` | Connected dot, Diabetes accent, low risk |
| `accentRose` | `#FF8FA3` | Heart accent, offline dot, high risk |

### Derived Light Mode (WCAG AA Verified >= 4.82:1)
Derived from the same hue family in `lib/theme/design_tokens.dart` (`AppV3Tokens.light`), with `ThemeMode.dark` as default and `System / Light / Dark` selectable in Settings:
- `bgCanvas`: `#F6F5FA` | `bgCardSolid`: `#FFFFFF` | `surfaceGlass`: `#FBFBFD`
- `textPrimary`: `#141624` (16.55:1 on canvas) | `textBodyWarm`: `#2E3247` (11.64:1) | `textSecondary`: `#565B73` (6.17:1)
- `accentLavender`: `#5B46D6` (5.88:1) | `accentViolet`: `#533EC8` (6.70:1) | `accentPeach`: `#9E430E` (5.93:1) | `accentMint`: `#0C6E5A` (5.70:1) | `accentRose`: `#B22241` (6.05:1)
- `ctaForeground`: `#FFFFFF` (7.26:1 on `#533EC8`, 6.44:1 on `#9E430E`)

---

## 3. Component Library (`flutter_app/lib/widgets/`)
- `AmbientScaffold` (`ambient_scaffold.dart`): Root `#0B0D14` / `#F6F5FA` scaffold with drifting radial-glow orbs (respects `MediaQuery.disableAnimationsOf`, mirrored in RTL).
- `FloatingNavBar` (`floating_nav_bar.dart`): `68dp` frosted pill bar (`BackdropFilter` blur 18, `r26`, `gradNavActive`).
- `AppGlassCard`, `FeaturedGradientCard`, `CollapsibleAccordionCard` (`app_card.dart`): Glass, 1dp gradient-bordered, and `AnimatedSize` + `250ms` chevron accordions.
- `PrimaryGradientButton`, `SecondaryGlassButton`, `CircleIconButton`, `StepperButton` (`app_buttons.dart`): `56dp` CTAs and `44dp` visual / `48dp` hit-target buttons.
- `RiskRingMini`, `RiskGauge` (`risk_gauge.dart`): `68×68dp` ring and `236×236dp` 270° arc gauge with `1600ms` count-up and breathing glow.
- `WaffleGrid` (`waffle_grid.dart`): `10×10` staggered dot grid for Model Report.
- `FactorBar` (`factor_bar.dart`): Animated `8dp` gradient impact bars.
- `SegmentedTabs` (`segmented_tabs.dart`), `StatusDot` (`status_dot.dart`), `InfoBanner` (`info_banner.dart`), `StatTile` (`stat_tile.dart`), `SectionHeader` (`section_header.dart`), `SkeletonLoader` / `ErrorState` / `EmptyState` (`state_views.dart`), `V3Icon` (`v3_icons.dart`).

---

## 4. Deviations from HTML & Reasons
1. **Omitted `Share` button on Result**: `share_plus` is not in `pubspec.yaml` and no share sheet exists.
2. **Omitted manual `Save` button on Result**: Predictions auto-save to `HistoryService`.
3. **Omitted dynamic `Alert threshold` badge on Result**: `/predict` API response does not return a `threshold` field.
4. **`How reliable is this?` accordion on Sleep only**: Only Sleep has real reliability metrics (`89 train / 27 test`, `1/6 = 16.7%`); Diabetes/Heart omit it.
5. **Neutral static Home eyebrow (`Health Check-in` / `الفحص الصحي`)**: Replaces HTML time-of-day greeting (`Good evening`) per project rules.
6. **2-step wizard for Sleep**: Sleep schema has `basics` + `vitals` and zero lab fields, so empty `Lab values` step is omitted.
7. **Touch targets expanded to `48×48dp`**: HTML `44×44` buttons and `<30px` text links preserve visual size while expanding hit-test areas to meet Material/WCAG `48dp` minimum.
8. **Static TTF font instances**: Instantiated static weights from variable `Fraunces` and `Manrope` TTFs via `fontTools` so Flutter renders exact weights (`400` Fraunces, `800` Manrope) on Android.
