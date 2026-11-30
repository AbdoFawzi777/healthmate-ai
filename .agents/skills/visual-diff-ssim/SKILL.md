---
name: visual-diff-ssim
description: Compute visual similarity (SSIM, MSE, pixel diff) between HTML reference renders and Flutter phone screenshots using Pillow, OpenCV, and scikit-image.
---
# Visual Diff & SSIM Comparison

1. Resize or crop phone screenshots (excluding Android system status/nav bars if needed) to match the HTML reference aspect ratio/dimensions.
2. Compute `skimage.metrics.structural_similarity(imgA, imgB, channel_axis=2)` and mean absolute color difference.
3. Generate side-by-side comparison or diff heatmap images in scratch space when score < 0.85, and inspect both images directly to diagnose spacing, color, radius, font, or icon mismatches.
