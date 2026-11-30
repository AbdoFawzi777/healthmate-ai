---
name: wcag-contrast-check
description: Verify WCAG 2.1 AA/AAA color contrast ratios for all foreground/background color pairs in light and dark themes.
---
# WCAG Contrast Checking

1. Compute relative luminance $L = 0.2126 R + 0.7152 G + 0.0722 B$ (linearized sRGB) and contrast ratio $(L_1 + 0.05) / (L_2 + 0.05)$.
2. Check every text/background and icon/background pair in both light and dark modes:
   - Normal text (<18pt / <14pt bold): >= 4.5:1 (AA)
   - Large text (>=18pt / >=14pt bold) & UI components/icons: >= 3.0:1 (AA)
3. If the HTML design has a pair below AA, document it in the gap/deviation list and apply the minimal luminance adjustment to meet AA.
