# HealthMate AI — Design System & UX Architecture (`ui-v2`)

## 1. Design Principles
1. **Calm, Trustworthy Clinical Clarity**: Muted clinical teal and slate tones replace heavy saturated gradients, reducing visual fatigue and keeping focus on risk explanations and disclaimers.
2. **Progressive Disclosure**: Ordinary users see plain-language risk summaries and natural frequencies first (e.g., *"catches ~81 of 100 at-risk cases"*); technical ML benchmarks (OOF thresholds, Nested CV, Brier scores) live inside expandable **Technical details** sections.
3. **Never Color Alone**: Every risk tier (`Low`, `Medium`, `High`) pairs semantic color with an explicit icon and text label.
4. **Accessibility & Bilingual Parity**: Minimum `48dp` touch targets, full `Semantics` labels, `1.5x` text-scale resilience, bundled `Inter` + `IBM Plex Sans Arabic` fonts (no network font fetching), and complete RTL mirroring.
5. **Respect System Motion**: Subtle 180–550ms transitions and gauge animations automatically collapse to `Duration.zero` when `MediaQuery.disableAnimationsOf(context)` is enabled.

---

## 2. Color Tokens & WCAG AA Contrast Ratios

All foreground/background pairs were programmatically verified to exceed **WCAG AA** (`>= 4.5:1` for normal body text, `>= 3.0:1` for large text).

### Light Palette
| Token | Hex | Paired Background | Contrast Ratio |
| :--- | :--- | :--- | :---: |
| `onSurface` | `#111827` | `surface` (`#FFFFFF`) | **17.74 : 1** |
| `onSurface` | `#111827` | `background` (`#F7F9FA`) | **16.80 : 1** |
| `onSurfaceMuted` | `#4B5563` | `surface` (`#FFFFFF`) | **7.56 : 1** |
| `primary` | `#0D6E6E` | `onPrimary` (`#FFFFFF`) | **6.05 : 1** |
| `secondary` | `#2B5B84` | `onSecondary` (`#FFFFFF`) | **7.16 : 1** |
| `riskLow` | `#157347` | `riskLowBg` (`#E8F5EE`) | **5.24 : 1** |
| `riskMedium` | `#8A4F00` | `riskMediumBg` (`#FFF4E0`) | **6.02 : 1** |
| `riskHigh` | `#B42318` | `riskHighBg` (`#FEECEB`) | **5.76 : 1** |
| `info` | `#1D4ED8` | `infoBg` (`#EFF6FF`) | **6.16 : 1** |

### Dark Palette
| Token | Hex | Paired Background | Contrast Ratio |
| :--- | :--- | :--- | :---: |
| `onSurface` | `#F1F5F9` | `background` (`#0B1218`) | **17.21 : 1** |
| `onSurface` | `#F1F5F9` | `surface` (`#131D26`) | **15.57 : 1** |
| `onSurfaceMuted` | `#94A3B8` | `surface` (`#131D26`) | **6.65 : 1** |
| `primary` | `#4FD1C5` | `onPrimary` (`#082022`) | **9.08 : 1** |
| `riskLow` | `#4ADE80` | `riskLowBg` (`#122D21`) | **8.47 : 1** |
| `riskMedium` | `#FBBF24` | `riskMediumBg` (`#2C2210`) | **9.36 : 1** |
| `riskHigh` | `#F87171` | `riskHighBg` (`#311619`) | **6.03 : 1** |
| `info` | `#60A5FA` | `infoBg` (`#14233B`) | **6.19 : 1** |

---

## 3. Typography & Bundled Fonts
- **Latin**: `Inter` (variable font, SIL Open Font License — `assets/fonts/Inter-OFL.txt`)
- **Arabic**: `IBM Plex Sans Arabic` (Regular, Medium, SemiBold, Bold, SIL Open Font License — `assets/fonts/IBMPlexSansArabic-OFL.txt`)
- **Scale**: `displayLarge` (32sp), `displayMedium` (26sp), `headlineMedium` (22sp), `headlineSmall` (18sp), `titleLarge` (17sp), `titleMedium` (15sp), `bodyLarge` (15sp), `bodyMedium` (13.5sp), `bodySmall` (12sp), `labelLarge` (14sp), `labelMedium` (12sp), `labelSmall` (11sp).

---

## 4. Spacing, Radius & Motion Scales
- **Spacing**: `4 / 8 / 12 / 16 / 24 / 32` (`AppSpacing.xs` through `xxl`)
- **Radius**: `8 / 12 / 16 / 24 / 999` (`AppRadius.sm`, `md`, `lg`, `xl`, `pill`)
- **Motion**: `fast` (180ms), `normal` (260ms), `slow` (550ms) with `Curves.easeOutCubic`.

---

## 5. Component Library (`lib/widgets/`)
- `AppCard`: Surface container with subtle outline border and `AppRadius.lg`.
- `SectionHeader`: Title + optional trailing action.
- `InfoBanner`: `info | warning | danger | success` semantic banner with icon and optional `onTap`.
- `StatTile`: Large numeric readout paired with a concise muted label.
- `RiskGauge`: Animated custom-painted arc gauge with semantic color, icon, and risk percentage.
- `FactorBar`: Horizontal biomarker contribution bar with semantic impact badge.
- `PrimaryButton` / `SecondaryButton`: 48dp+ tactile buttons with press scale and light haptics.
- `SegmentedTabs`: Single-line non-wrapping segmented control.
- `StatusDot`: Compact connection indicator (`Online` / `Offline`).
- `EmptyState` / `ErrorState` / `SkeletonLoader`: Friendly states with expandable technical details and inline retry.

---

## 6. Before / After Visual Verification (`docs/screenshots/v2/`)
Screenshots captured on physical Android 15 device (`NIC-LX2`) in `docs/screenshots/v2/` document the redesigned screens across English/Arabic, Light/Dark, and `1.3x` text scale.
