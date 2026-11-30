import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';

/// v3 section header with optional `48dp` min-height action link or trailing
/// count label.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? trailingText;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.trailingText,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final v3 = AppV3Tokens.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: textTheme.titleLarge?.copyWith(
              color: v3.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (trailingText != null)
          Text(
            trailingText!,
            style: textTheme.bodySmall?.copyWith(
              color: v3.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        if (actionLabel != null && onAction != null)
          Semantics(
            button: true,
            label: actionLabel,
            child: TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: v3.accentLavender,
                textStyle: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Text(actionLabel!),
            ),
          ),
      ],
    );
  }
}
