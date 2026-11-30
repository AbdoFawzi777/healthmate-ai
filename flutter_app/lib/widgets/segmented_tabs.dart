import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/design_tokens.dart';

class SegmentedTabItem<T> {
  final T value;
  final String label;
  final IconData? icon;

  const SegmentedTabItem({
    required this.value,
    required this.label,
    this.icon,
  });
}

/// `r18` glass segmented tab container with `4dp` padding and `44dp` visual
/// (`48dp` hit target) animated `gradTabActive` pill.
class SegmentedTabs<T> extends StatelessWidget {
  final List<SegmentedTabItem<T>> items;
  final T selected;
  final ValueChanged<T> onChanged;

  const SegmentedTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: v3.surfaceGlass,
        borderRadius: BorderRadius.circular(AppRadius.r18),
        border: Border.all(color: v3.borderSubtle, width: 1),
      ),
      child: Row(
        children: items.map((item) {
          final isSelected = item.value == selected;
          final fg = isSelected ? v3.textPrimary : v3.textSecondary;

          return Expanded(
            child: Semantics(
              button: true,
              selected: isSelected,
              label: item.label,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (!isSelected) {
                      HapticFeedback.selectionClick();
                    }
                    onChanged(item.value);
                  },
                  child: Center(
                    child: AnimatedContainer(
                      duration: AppMotion.duration(context, AppMotion.fast),
                      curve: AppMotion.standardCurve,
                      height: 44,
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        gradient: isSelected ? v3.gradTabActive : null,
                        borderRadius: BorderRadius.circular(AppRadius.r14),
                        border: isSelected
                            ? Border.all(color: v3.borderSubtle, width: 1)
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (item.icon != null) ...[
                            Icon(item.icon, size: 16, color: fg),
                            const SizedBox(width: 5),
                          ],
                          Flexible(
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: textTheme.labelMedium?.copyWith(
                                color: fg,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
