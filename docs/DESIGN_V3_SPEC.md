# HealthMate AI v3 — Design Specification

> **Source Audit**: Extracted directly from the 5 unpacked HTML design templates in `docs/design_source/unpacked/`:
> - `0fa2bdfb-001a-46cd-b444-9296b8c93ca2.html` (**Home**)
> - `64e255e9-2095-4da7-acc3-0b945f32e01f.html` (**Form**)
> - `22289a60-083f-4603-8d57-348826e4f41e.html` (**Result**)
> - `e9826872-8472-4699-bb4a-91f2d3314a7f.html` (**Model Report**)
> - `a5923c73-4adb-4dc0-86eb-8c6a25c8c0d4.html` (**Home Arabic / RTL**)

---

## 1. Exact Token Table

> **Theme Mode Note**: All 5 HTML design templates are **Dark-Mode only** (inline styles; no CSS `:root`, `[data-theme="dark"]`, or `.dark` custom properties are defined in the HTML source). **Light Mode tokens are not present in the design source**—if Light Mode is required in Flutter, it must be derived separately or the app should default to this dark theme.
>
> **Unit Mapping**: Base mobile viewport is `390 × 844 px` (`1 px = 1.0 dp` in Flutter logical pixels).

### 1.1 Color Palette (Dark Mode)

| Token Name | CSS Value | Flutter `Color` | Usage |
| :--- | :--- | :--- | :--- |
| `bgCanvas` | `#0B0D14` | `Color(0xFF0B0D14)` | Root scaffold background, CTA dark text |
| `bgCardSolid` | `#131624` | `Color(0xFF131624)` | Gradient-border card inner fill (`Last check`) |
| `bgNavGlass` | `rgba(20, 23, 35, 0.84)` / `0.90` | `Color(0xD6141723)` / `Color(0xE6141723)` | Floating bottom nav (`0.84` Home, `0.90` Model Report) |
| `surfaceGlass` | `rgba(255, 255, 255, 0.045)` | `Color(0x0BFFFFFF)` | Standard card, banner, tab bar, accordion container |
| `surfaceGlassHover` | `rgba(255, 255, 255, 0.09)` | `Color(0x17FFFFFF)` | `.lift:hover` card background |
| `surfaceControl` | `rgba(255, 255, 255, 0.05)`–`0.07` | `Color(0x0DFFFFFF)`–`Color(0x12FFFFFF)` | Connected pill, circle back/share buttons, stepper buttons (`0.06`), icon arrow badge (`0.07`) |
| `surfaceControlHover` | `rgba(255, 255, 255, 0.12)` | `Color(0x1FFFFFFF)` | `.step:hover` |
| `borderSubtle` | `rgba(255, 255, 255, 0.07)`–`0.10` | `Color(0x12FFFFFF)`–`Color(0x1AFFFFFF)` | Tech row divider (`0.07`), card border (`0.09`), nav & pill border (`0.10`) |
| `borderControl` | `rgba(255, 255, 255, 0.12)`–`0.16` | `Color(0x1FFFFFFF)`–`Color(0x29FFFFFF)` | Circle/stepper buttons (`0.12`), badge (`0.14`), Save button (`0.16`) |
| `textPrimary` | `#F3F1FA` | `Color(0xFFF3F1FA)` | Primary headings, values, active nav label, thumb fill |
| `textBodyWarm` | `#E4DFF2` | `Color(0xFFE4DFF2)` | Expanded accordion body, recommendation text, model caption/note |
| `textSecondary` | `#A4A9BE` | `Color(0xFFA4A9BE)` | Subtitles, units, inactive nav labels, disclaimers, axis bounds |
| `accentLavender` | `#C9BEFF` | `Color(0xFFC9BEFF)` | `<em>` headline emphasis, "Learn more", "Use demo value", focus ring, Sleep icon |
| `accentViolet` | `#9B8CFF` | `Color(0xFF9B8CFF)` | Primary gradient start, slider active track & thumb border, gauge gradient start |
| `accentVioletSoft` | `#B9A8FF` | `Color(0xFFB9A8FF)` | Sleep dot grid (`ModelReport`), shield icon badge (`Result`) |
| `accentOrbViolet` | `#7B6CF0` | `Color(0xFF7B6CF0)` | Ambient background blur orb (top-left/top-right) |
| `accentPeach` | `#FFB48A` | `Color(0xFFFFB48A)` | Info icon stroke, "Lab test" badge, alert threshold tick, raises-estimate bar start, CTA gradient end |
| `accentOrbPeach` | `#FF9E7A` | `Color(0xFFFF9E7A)` | Ambient background blur orb (mid-right/lower-left) |
| `accentMint` | `#6FD8C0` | `Color(0xFF6FD8C0)` | Connected pulse dot, Diabetes icon/ring/badge, lowers-estimate bar start, Heart "Good" badge |
| `accentOrbMint` | `#3FC7AE` | `Color(0xFF3FC7AE)` | Ambient background blur orb (bottom-left / behind gauge) |
| `accentRose` | `#FF8FA3` | `Color(0xFFFF8FA3)` | Heart icon/dot grid, Sleep "Experimental" badge, raises-estimate bar end |

### 1.2 Gradients

| Name | CSS Definition | Usage |
| :--- | :--- | :--- |
| `gradPrimaryCta` | `linear-gradient(120deg, #9B8CFF, #FFB48A)` | Primary CTA buttons (`Get my estimate`, `Done`) |
| `gradBorderFeatured` | `linear-gradient(#131624, #131624) padding-box, linear-gradient(120deg, #9B8CFF, #FFB48A 55%, #6FD8C0) border-box` | Featured `Last check` card border (`1px` transparent border) |
| `gradNavActive` | `linear-gradient(135deg, rgba(155,140,255,.3), rgba(255,180,138,.18))` | Active bottom nav tab pill |
| `gradTabActive` | `linear-gradient(135deg, rgba(155,140,255,.35), rgba(255,180,138,.2))` | Active segmented tab in `ModelReport` |
| `gradGaugeArc` | `linearGradient(x1=0, y1=0, x2=1, y2=1)` `#9B8CFF` → `#6FD8C0` | Result 270° SVG gauge arc |
| `gradProgressStep` | `linear-gradient(90deg, #9B8CFF, #FFB48A)` | Form 3-step progress bar |
| `gradBarRaise` | `linear-gradient(90deg, #FFB48A, #FF8FA3)` | Result factor bar ("raises estimate") |
| `gradBarLower` | `linear-gradient(90deg, #6FD8C0, #9B8CFF)` | Result factor bar ("lowers estimate") |
| `gradIconDiabetes` | `linear-gradient(135deg, rgba(111,216,192,.3), rgba(111,216,192,.05))` | Home Diabetes model icon box |
| `gradIconHeart` | `linear-gradient(135deg, rgba(255,143,163,.3), rgba(255,143,163,.05))` | Home Heart model icon box |
| `gradIconSleep` | `linear-gradient(135deg, rgba(185,168,255,.3), rgba(185,168,255,.05))` | Home Sleep model icon box |
| `gradBottomFade` | `linear-gradient(180deg, rgba(11,13,20,0), #0B0D14 38%)` | Form sticky bottom CTA backdrop |

### 1.3 Typography

| Role | Font Family | Weight | Size (`px`/`dp`) | Line Height | Letter Spacing | Usage |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `displayHeroEn` | `Fraunces, Georgia, serif` | `400` | `35` (`34` Report, `29` Result) | `1.08` (`1.1` Report, `1.15` Result) | `-0.01em` | Screen `<h1>` headlines (italic `<em>` in `#C9BEFF`) |
| `displayHeroAr` | `'IBM Plex Sans Arabic', system-ui, sans-serif` | `600` | `32` | `1.3` | `0` | Arabic `<h1>` headline (non-italic `<span>` in `#C9BEFF`) |
| `metricHero` | `Manrope, system-ui, sans-serif` | `800` | `60` (Result) / `54` (Report) / `42` (Form Glucose) | `1.0` | `-0.03em` (`-0.02em` Form) | Big numeric readouts |
| `metricTile` | `Manrope` | `800` | `24` (Report tile) / `22` (Form compact) | `1.0`–`1.2` | `-0.02em` (Report) | KPI tile values, compact steppers |
| `titleCard` | `Manrope` / `IBM Plex Sans Arabic` | `700` | `18` (`19` Ar) / `16` (`16.5` Ar) / `15` | `1.2`–`1.3` | `0` | Card titles, section headers, CTA (`16px`, `800`) |
| `body` | `Manrope` / `IBM Plex Sans Arabic` | `400`–`600` | `13.5`–`14` | `1.45`–`1.55` | `0` | Descriptions, captions, action items |
| `caption` | `Manrope` / `IBM Plex Sans Arabic` | `400`–`700` | `12`–`13` | `1.35`–`1.5` | `0.02em` (greeting) | Subtitles, disclaimers, accordion body |
| `microBadge` | `Manrope` / `IBM Plex Sans Arabic` | `600`–`700` | `10.5`–`11.5` | `1.2` | `0.14em` (`RISK SCORE`) | Pills, nav labels (`11px` En / `11.5px` Ar), units (`10.5px`) |

### 1.4 Radii, Shadows, Blur & Spacing

- **Border Radii (`dp`)**:
  - `99` (`BorderRadius.circular(999)`): Pills, badges, progress bars, slider track
  - `26`: Featured `Last check` card, floating bottom nav bar, Model Report hero card
  - `24`: Form input cards, Result section cards
  - `22`: Home model cards, Technical details accordion
  - `20`: Primary/secondary CTA buttons, Report KPI tiles, Report note banner
  - `18`: Bottom nav active tab item, Report segmented tab bar
  - `16`: Disclaimer banner, Form "About" accordion, `48×48` model icon boxes
  - `14`: Stepper buttons (`44×44`), Report tab button (`44` height)
  - `12`: Result "What to do next" icon boxes (`38×38`)
  - `50%` (`BoxShape.circle`): Ambient orbs, connected dot, back/share/arrow-circle buttons, waffle dots (`14×14`), slider thumb (`26×26`)
- **Shadows & Blur**:
  - `shadowNav`: `0 18px 40px rgba(0, 0, 0, 0.45)` + `backdrop-filter: blur(18px)`
  - `shadowCta`: `0 10px 30px rgba(155, 140, 255, 0.30)` (hover: `0 14px 36px rgba(155, 140, 255, 0.45)`)
  - `shadowThumb`: `0 4px 16px rgba(155, 140, 255, 0.55)`
  - `gaugeGlow`: `drop-shadow(0 0 26px rgba(111, 216, 192, 0.32))`
  - Ambient orbs: `filter: blur(72px)` / `blur(74px)` / `blur(80px)` / `blur(84px)`
- **Spacing**:
  - Screen horizontal padding: `20dp` (`nav` inset `16dp`, `bottom: 18dp`, `height: 68dp`)
  - Top padding: `36dp` (Home, ModelReport), `30dp` (Form, Result)
  - Vertical gaps: `18dp` (Home main), `12dp`–`14dp` (card stacks), `14dp`–`18dp` (card internal padding)

### 1.5 Animations & Transitions

| Keyframe / Class | Duration | Delay | Curve | Behavior |
| :--- | :--- | :--- | :--- | :--- |
| `rise` | `600ms`–`700ms` | `20ms`–`900ms` staggered | `ease` (`both`) | `opacity: 0 → 1`, `translateY(16px → 0)` |
| `d1` / `d2` (Orbs) | `15s`–`22s` | `0ms` | `ease-in-out` infinite | Ambient orb drift + scale (`1 ↔ 1.18`, `1.1 ↔ 0.92`) |
| `pulse` | `2000ms` | `0ms` | `linear` infinite | Connected dot halo `rgba(111,216,192,.6 → 0)` |
| `ringfill` (Home) | `1600ms` | `500ms` | `ease-out` (`both`) | `stroke-dasharray: 0 200 → 26.5 200` |
| `arcfill` (Result) | `1600ms` | `350ms` | `Cubic(0.2, 0.8, 0.2, 1)` | `stroke-dasharray: 0 578 → 70.2 578` + `rAF` count-up (`1 - (1-t)^3`) |
| `breathe` (Result) | `6000ms` | `0ms` | `ease-in-out` infinite | Gauge glow `opacity: 0.55 ↔ 1.0`, `scale: 1 ↔ 1.06` |
| `grow` (Form/Result) | `1000ms`–`1200ms` | `300ms`–`1000ms` | `ease-out` (`both`) | `scaleX(0 → 1)` from left |
| `popA` / `popB` (Report) | `450ms` | `i * 9ms` (`0..891ms`) | `ease` (`both`) | Waffle dot `opacity: 0 → 1`, `scale(0.2 → 1)` (toggles on tab change) |
| `.lift` / `.up` / `.tile` | `250ms` | `0ms` | `ease` | Hover `translateY(-3px)` |
| `.step` | `150ms`–`200ms` | `0ms` | `ease` | Active `scale(0.92)` |
| Chevron rotation | `250ms` | `0ms` | `ease` | `0° ↔ 180°` on accordion toggle |
| Reduced motion | `0ms` | — | — | `@media (prefers-reduced-motion: reduce)` disables all animations/transitions |

---

## 2. Screen-by-Screen Spec

### Screen 1: HealthMate Home (`0fa2bdfb...html`) & Home Arabic (`a5923c73...html`)
- **Viewport**: `390 × 844`, non-scrolling layout with 3 ambient blurred orbs (`#7B6CF0`, `#FF9E7A`, `#3FC7AE`).
- **Header**: Greeting (`Good evening` / `مساء الخير`) + Fraunces `35px` title (`Check in with your health`) or IBM Plex Sans Arabic `32px` (`تابع صحتك بخطوات بسيطة`), paired with `Connected` / `متصل` status pill with pulsing mint dot.
- **Disclaimer Banner**: Full-width tappable glass button with peach info icon, text (`Educational estimates, not a diagnosis`), and lavender `Learn more` CTA. *(Note: modal/sheet target not implemented in HTML).*
- **Featured Last Check Card**: Gradient-bordered `#131624` card linking to `Result`:
  - `68×68` circular ring (`16%`, `#6FD8C0`), timestamp (`Last check · 2 h ago`), title (`Diabetes`), mint status pill (`Lower estimated risk`), trailing arrow (`flipped` in RTL).
- **Model Selection List (`Start a new check` · `3 models`)**:
  - **Diabetes** (`#6FD8C0` droplet icon, `Glucose · BMI · Age · Insulin`) → links to `Form`
  - **Heart** (`#FF8FA3` heart icon, `Blood pressure · Cholesterol · Chest pain`)
  - **Sleep** (`#C9BEFF` moon icon, `Age · Heart rate · Steps · Activity`)
- **Floating Bottom Navigation**: `Home` (active gradient pill), `Models`, `History`, `Settings`.
- **RTL Adaptation (`HomeArabic`)**: `<html lang="ar" dir="rtl">`, orbs mirrored (`left` ↔ `right`), directional arrow SVG path flipped (`M19 12H5M11 6l-6 6 6 6`), percentage `16%` wrapped in `direction: ltr`, Arabic numerals (`٣ نماذج`).

### Screen 2: HealthMate Form (`64e255e9...html`)
- **Viewport**: `390 × 844` with 2 ambient orbs (`#7B6CF0`, `#FF9E7A`).
- **Top Bar**: Circular `44×44` Back button → `Home`, centered title (`Diabetes check` / `Step 2 of 3`), `44px` spacer.
- **Step Progress**: 3-segment bar (`Basics` 100%, `Vitals` 62% animated, `Lab values` 0%).
- **Collapsible Accordion (`About this form`)**: Toggles `about` boolean; expands peach-tinted info box explaining `Lab test` demo values.
- **Interactive Inputs** (initial state `{ g: 120, ins: 79, bmi: 27.5, about: false }`):
  1. **Plasma glucose** (expanded card): `Lab test` badge, `-`/`+` `44×44` steppers (`±1`, range `40–300 mg/dL`), `42px` bold readout, custom range slider with dynamic `#9B8CFF` fill.
  2. **Insulin** (compact card): `Lab test` badge, `Use demo value` reset link, `-`/`+` steppers (`±5`, range `0–850 mu U/ml`), `22px` readout.
  3. **Body mass index** (compact card): Subtitle `Weight (kg) / height (m)²`, `-`/`+` steppers (`±0.5`, range `12–65 kg/m²`), `22px` readout (`toFixed(1)`).
- **Sticky Bottom Bar**: Gradient fade `#0B0D14`, primary CTA `Get my estimate` → `Result`, secondary text button `Reset to demo values`.

### Screen 3: HealthMate Result (`22289a60...html`)
- **Viewport**: `390 × 1200` (scrollable) with breathing mint glow + 2 orbs.
- **Top Bar**: Circular Back (`Form`), `Your estimate`, Circular Share button.
- **Hero Gauge**: `236×236` 270° SVG arc (`16.2%` animated count-up, `RISK SCORE` label, `#FFB48A` alert threshold tick at `29%`, legend `Alert threshold 29%`).
- **Summary**: Mint pill `Category: Low`, Fraunces `29px` headline `Lower estimated risk of diabetes`, explanatory copy.
- **What influenced this (`Top 4 factors`)**: 4 animated horizontal bars:
  - `Glucose` (`72%`, raises, peach-rose)
  - `BMI` (`46%`, raises, peach-rose)
  - `Age` (`58%`, lowers, mint-violet)
  - `Insulin` (`30%`, lowers, mint-violet)
- **What to do next**: 2 rows with `38×38` icon badges (shield: share with doctor; flask: re-check after labs).
- **Collapsible Accordion (`How reliable is this?`)**: `Fair` lavender badge, expands model sensitivity/false-alarm summary.
- **Footer**: Peach info disclaimer + `Done` (gradient CTA → `Home`) & `Save` (outlined button).

### Screen 4: HealthMate Model Report (`e9826872...html`)
- **Viewport**: `390 × 844`, scrollable body (`padding-bottom: 118px`) + floating bottom nav (`Models` active).
- **Header**: Fraunces `34px` `Model report` + subtitle.
- **Segmented Tab Control**: `Diabetes` (`#6FD8C0`, 81/100, `Fair`), `Heart` (`#FF8FA3`, 86/100, `Good`), `Sleep` (`#B9A8FF`, 70/100, `Experimental`).
- **100-Dot Waffle Chart Card**: Subtitle + `Reliability` pill, `10×10` grid of `14px` circles (`6px` gap) animating via `popA`/`popB` on tab switch, `54px` big score (`out of 100`), plain-language caption.
- **3 KPI Tiles**: Equal-width cards (`Recall`/`Accuracy`, `Precision`/`Macro recall`, `AUC`/`Insomnia`).
- **Limitation Callout**: Peach-tinted (`rgba(255,180,138,.08)`) note box.
- **Collapsible Accordion (`Technical details`)**: 4 key-value rows separated by `1px` `rgba(255,255,255,.07)` dividers.

---

## 3. Component Map (HTML → Flutter)

| HTML Element / Pattern | Flutter Widget & Key Properties |
| :--- | :--- |
| `390×844` root + blurred `50%` orbs | `Scaffold(backgroundColor: Color(0xFF0B0D14))` + `Stack` with `Positioned` `ImageFiltered(imageFilter: ImageFilter.blur(sigmaX: 72..84, sigmaY: 72..84))` or radial `DecoratedBox` |
| Glass Card (`rgba(255,255,255,.045)`, `border: .09`, `r: 22–26`) | `Container` with `BoxDecoration(color: Color(0x0BFFFFFF), borderRadius: BorderRadius.circular(24), border: Border.all(color: Color(0x17FFFFFF)))` |
| Gradient-Border Card (`Last check`) | `DecoratedBox` with outer `LinearGradient` (`#9B8CFF`, `#FFB48A`, `#6FD8C0`) + `Padding(EdgeInsets.all(1))` + inner `Container(color: Color(0xFF131624), borderRadius: BorderRadius.circular(25))` |
| Floating Frosted Bottom Nav (`68dp`, `blur(18px)`) | `ClipRRect(borderRadius: BorderRadius.circular(26))` → `BackdropFilter(filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18))` → `Container(height: 68, color: Color(0xD6141723))` |
| Gradient CTA (`56dp`, `r: 20`) | `InkWell` inside `DecoratedBox(decoration: BoxDecoration(gradient: gradPrimaryCta, borderRadius: BorderRadius.circular(20), boxShadow: [...]))` |
| Outlined Secondary Button (`Save`, `56dp`) | `OutlinedButton` with `RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))`, `side: BorderSide(color: Color(0x29FFFFFF))` |
| Stepper `-` / `+` Button (`44×44`, `r: 14`) | `SizedBox(width: 44, height: 44)` + `Material` / `InkWell` with `scale(0.92)` on tap down |
| Range Slider (`.rng`) | `SliderTheme` with `trackHeight: 6`, `RoundSliderThumbShape(enabledThumbRadius: 13)` + custom `Slider` painting `#F3F1FA` center / `#9B8CFF` border |
| 68dp Ring & 236dp 270° Arc Gauge | `CustomPaint` with `CustomPainter` (`SweepGradient` / `LinearGradient` shader, `StrokeCap.round`, `TweenAnimationBuilder<double>`) |
| 10×10 Waffle Dot Grid | `GridView.count(crossAxisCount: 10, mainAxisSpacing: 6, crossAxisSpacing: 6, shrinkWrap: true, physics: NeverScrollableScrollPhysics())` |
| Impact Factor Progress Bar (`8dp`) | `ClipRRect(borderRadius: BorderRadius.circular(99))` → `Stack` with `FractionallySizedBox(widthFactor: pct)` + `LinearGradient` |
| Collapsible Accordions (`About`, `Reliability`, `Tech`) | `AnimatedSize` / `AnimatedCrossFade` + `AnimatedRotation(turns: isOpen ? 0.5 : 0.0, duration: Duration(milliseconds: 250))` |
| Segmented Tab Bar (`ModelReport`) | `Container(padding: EdgeInsets.all(4), borderRadius: 18)` + `Row` of `Expanded` `GestureDetector`s with animated gradient pill |

---

## 4. Font & SVG Inventory

### 4.1 Fonts
- **Fraunces** (`400`, `600` embedded woff2 in En templates) — Display serif for English `<h1>` headlines.
- **Manrope** (`400`, `500`, `600`, `700`, `800` embedded woff2 in En templates) — Primary UI, body, and numeric font.
- **IBM Plex Sans Arabic** (`400`, `500`, `600`, `700` via Google Fonts stylesheet in `HomeArabic`) — Primary Arabic RTL font.

### 4.2 Inline SVGs & Icons (Stroke-based, `stroke-linecap="round"`, `stroke-linejoin="round"`)

| Icon / Graphic | ViewBox & Size | Stroke / Width | Screens |
| :--- | :--- | :--- | :--- |
| Info Circle (`i`) | `0 0 24 24` (`18`, `16`, `15`) | `#FFB48A`, `1.8`–`1.9` | Home, Form, Result, HomeAr |
| Checkmark | `0 0 24 24` (`12`, `14`) | `currentColor`, `2.6` | Home, Result, HomeAr |
| Arrow Right / Left (RTL) | `0 0 24 24` (`20`, `16`) | `#A4A9BE` / `currentColor`, `1.8`–`2.2` | Home, Form, HomeAr |
| Droplet (Diabetes) | `0 0 24 24` (`24`) | `currentColor`, `1.8` | Home, HomeAr |
| Heart | `0 0 24 24` (`24`) | `currentColor`, `1.8` | Home, HomeAr |
| Crescent Moon (Sleep) | `0 0 24 24` (`24`) | `currentColor`, `1.8` | Home, HomeAr |
| Nav: Home / Bar Chart / History / Sliders | `0 0 24 24` (`22`) | `currentColor`, `1.8` | Home, ModelReport, HomeAr |
| Chevron Down | `0 0 24 24` (`16`, `18`) | `currentColor`, `2.0` | Form, Result, ModelReport |
| Minus / Plus | `0 0 24 24` (`18`) | `currentColor`, `2.2` | Form |
| Share (Upload Arrow + Tray) | `0 0 24 24` (`19`) | `currentColor`, `1.8` | Result |
| Shield / Lab Flask | `0 0 24 24` (`19`) | `currentColor`, `1.8` | Result |
| 68×68 Progress Ring | `0 0 68 68` (`68`) | `7px` (`#6FD8C0` / `rgba(255,255,255,.1)`) | Home, HomeAr |
| 236×236 270° Risk Gauge | `0 0 220 220` (`236`) | `14px` (`url(#gg)` / `rgba(255,255,255,.09)`), tick `3px` `#FFB48A` | Result |
