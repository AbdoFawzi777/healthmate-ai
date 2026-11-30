import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import '../localization/app_localizations.dart';
import '../models/prediction_result.dart';
import '../providers/health_provider.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import '../widgets/ambient_scaffold.dart';
import '../widgets/app_card.dart';
import '../widgets/risk_gauge.dart';
import '../widgets/state_views.dart';
import '../widgets/v3_icons.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HealthProvider>(context, listen: false).loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final provider = Provider.of<HealthProvider>(context);
    final v3 = AppV3Tokens.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final textTheme = Theme.of(context).textTheme;

    final filtered = _selectedFilter == 'all'
        ? provider.history
        : provider.history.where((h) => h.model == _selectedFilter).toList();

    return AmbientScaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.screenHorizontal,
                AppSpacing.lg,
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      loc.tr('history'),
                      style: AppTheme.displayHero(
                        isRtl,
                        color: v3.textPrimary,
                      ),
                    ),
                  ),
                  if (provider.history.isNotEmpty)
                    Semantics(
                      button: true,
                      label: loc.tr('clear_history'),
                      child: TextButton.icon(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          provider.clearHistory();
                        },
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          foregroundColor: v3.accentRose,
                          backgroundColor:
                              v3.accentRose.withValues(alpha: 0.10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.r999),
                            side: BorderSide(
                              color: v3.accentRose.withValues(alpha: 0.25),
                              width: 1,
                            ),
                          ),
                        ),
                        icon: Icon(
                          Icons.delete_sweep_outlined,
                          size: 18,
                          color: v3.accentRose,
                        ),
                        label: Text(
                          loc.tr('clear_history'),
                          style: textTheme.labelMedium?.copyWith(
                            color: v3.accentRose,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Model Filter Chips (48dp height v3 glass/gradient pills)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.screenHorizontal,
                AppSpacing.xs,
                AppSpacing.screenHorizontal,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  _buildFilterChip(
                    context,
                    v3,
                    textTheme,
                    isRtl
                        ? 'الكل (${provider.history.length})'
                        : 'All (${provider.history.length})',
                    'all',
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilterChip(
                    context,
                    v3,
                    textTheme,
                    isRtl ? 'السكري' : 'Diabetes',
                    'diabetes',
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilterChip(
                    context,
                    v3,
                    textTheme,
                    isRtl ? 'القلب' : 'Heart',
                    'heart',
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilterChip(
                    context,
                    v3,
                    textTheme,
                    isRtl ? 'النوم' : 'Sleep',
                    'sleep',
                  ),
                ],
              ),
            ),

            Expanded(
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: 118),
                      child: EmptyState(
                        icon: Icons.history_rounded,
                        title: loc.tr('no_history'),
                        subtitle: loc.tr('no_history_sub'),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.screenHorizontal,
                        AppSpacing.xs,
                        AppSpacing.screenHorizontal,
                        118,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (ctx, idx) {
                        final item = filtered[idx];
                        return _buildHistoryItem(
                          context,
                          item,
                          provider,
                          loc,
                          v3,
                          textTheme,
                          isRtl,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    AppV3Tokens v3,
    TextTheme textTheme,
    String label,
    String value,
  ) {
    final selected = _selectedFilter == value;
    final duration = AppMotion.duration(context, AppMotion.fast);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.r999),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.r999),
          onTap: () {
            if (!selected) {
              HapticFeedback.selectionClick();
              setState(() => _selectedFilter = value);
            }
          },
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.standardCurve,
            height: 48,
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.lg,
            ),
            decoration: BoxDecoration(
              gradient: selected ? v3.gradTabActive : null,
              color: selected ? null : v3.surfaceGlass,
              borderRadius: BorderRadius.circular(AppRadius.r999),
              border: Border.all(
                color: selected ? v3.borderControl : v3.borderSubtle,
                width: 1,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: selected ? v3.textPrimary : v3.textSecondary,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryItem(
    BuildContext context,
    PredictionResult item,
    HealthProvider provider,
    AppLocalizations loc,
    AppV3Tokens v3,
    TextTheme textTheme,
    bool isRtl,
  ) {
    final lower = item.riskLevel.toLowerCase();
    final Color fg = switch (lower) {
      'high' => v3.accentRose,
      'medium' => v3.accentPeach,
      _ => v3.accentMint,
    };

    final String modelTitle = switch (item.model) {
      'heart' => loc.tr('heart_short'),
      'sleep' => loc.tr('sleep_short'),
      _ => loc.tr('diabetes_short'),
    };

    final String riskBadgeText = switch (lower) {
      'high' => loc.tr('risk_high'),
      'medium' => loc.tr('risk_medium'),
      _ => loc.tr('risk_low'),
    };

    final formattedDate = DateFormat.yMMMd().add_jm().format(item.timestamp);

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.xl,
        ),
        decoration: BoxDecoration(
          color: v3.accentRose.withValues(alpha: 0.20),
          borderRadius: BorderRadius.circular(AppRadius.r24),
          border: Border.all(
            color: v3.accentRose.withValues(alpha: 0.45),
            width: 1,
          ),
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: v3.accentRose,
          size: 24,
        ),
      ),
      onDismissed: (_) {
        provider.deleteHistoryItem(item.id);
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: v3.bgCardSolid,
            behavior: SnackBarBehavior.floating,
            content: Text(
              loc.tr('deleted_item'),
              style: textTheme.bodyMedium?.copyWith(color: v3.textPrimary),
            ),
            action: SnackBarAction(
              label: loc.tr('undo'),
              textColor: v3.accentLavender,
              onPressed: () => provider.restoreHistoryItem(item),
            ),
          ),
        );
      },
      child: AppGlassCard(
        semanticLabel: '$modelTitle, ${item.label}, $formattedDate',
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ResultScreen(result: item)),
          );
        },
        child: Row(
          children: [
            RiskRingMini(
              riskScore: item.riskScore,
              riskLevel: item.riskLevel,
              size: 56,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    modelTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      color: v3.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: v3.textBodyWarm,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: fg.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AppRadius.r999),
                          border: Border.all(
                            color: fg.withValues(alpha: 0.30),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          riskBadgeText,
                          style: textTheme.labelSmall?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          formattedDate,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: v3.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            V3Icon.arrowDirectional(
              size: 18,
              color: v3.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
