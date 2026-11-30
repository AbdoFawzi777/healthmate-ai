import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/design_tokens.dart';
import 'v3_icons.dart';

class FloatingNavItem {
  final V3IconType icon;
  final String label;

  const FloatingNavItem({
    required this.icon,
    required this.label,
  });
}

/// Floating frosted bottom navigation bar (`68dp` height, `r26` radius,
/// `BackdropFilter` blur `18`, `bgNavGlass` fill, `borderSubtle` border,
/// `shadowNav`, active tab pill with `gradNavActive`).
class FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<FloatingNavItem> items;

  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final outerRadius = BorderRadius.circular(AppRadius.r26);

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.navInset,
        0,
        AppSpacing.navInset,
        AppSpacing.navBottom + bottomInset,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: outerRadius,
          boxShadow: v3.shadowNav,
        ),
        child: ClipRRect(
          borderRadius: outerRadius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: AppSpacing.navHeight,
              padding: const EdgeInsetsDirectional.all(6),
              decoration: BoxDecoration(
                color: v3.bgNavGlass,
                borderRadius: outerRadius,
                border: Border.all(color: v3.borderSubtle, width: 1),
              ),
              child: Row(
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final selected = index == currentIndex;
                  final fg = selected ? v3.textPrimary : v3.textSecondary;

                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: selected,
                      label: item.label,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (!selected) {
                            HapticFeedback.selectionClick();
                          }
                          onTap(index);
                        },
                        child: AnimatedContainer(
                          duration: AppMotion.duration(context, AppMotion.fast),
                          curve: AppMotion.standardCurve,
                          constraints: const BoxConstraints(minHeight: 48),
                          decoration: BoxDecoration(
                            gradient: selected ? v3.gradNavActive : null,
                            borderRadius: BorderRadius.circular(AppRadius.r18),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              V3Icon(
                                item.icon,
                                size: 22,
                                color: fg,
                                strokeWidth: selected ? 2.0 : 1.8,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      fontSize: isRtl ? 11.5 : 11,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: fg,
                                      height: 1.2,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
