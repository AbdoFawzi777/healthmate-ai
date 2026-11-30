import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';
import '../models/prediction_result.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import '../widgets/ambient_scaffold.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/factor_bar.dart';
import '../widgets/info_banner.dart';
import '../widgets/risk_gauge.dart';
import '../widgets/section_header.dart';
import '../widgets/v3_icons.dart';

class ResultScreen extends StatelessWidget {
  final PredictionResult result;

  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final isSleep = result.model == 'sleep' || result.model == 'sleep_health';

    final riskLevelLabel = switch (result.riskLevel.toLowerCase()) {
      'high' => loc.tr('risk_high'),
      'medium' => loc.tr('risk_medium'),
      _ => loc.tr('risk_low'),
    };
    final categoryPillLabel =
        isRtl ? riskLevelLabel : 'Category: ${result.riskLevel}';

    return AmbientScaffold(
      showMintOrb: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Bar (Back + centered "Your estimate" + 48dp spacer, no Share)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  CircleIconButton(
                    semanticLabel: loc.tr('back'),
                    onPressed: () => Navigator.pop(context),
                    icon: Transform.flip(
                      flipX: true,
                      child: V3Icon.arrowDirectional(
                        size: 18,
                        color: v3.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      loc.tr('your_estimate'),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        color: v3.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Scrollable Result Body
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xxl,
                ),
                children: [
                  // Hero 236x236dp 270° RiskGauge
                  Center(
                    child: RiskGauge(
                      riskScore: result.riskScore,
                      riskLevel: result.riskLevel,
                      riskLevelLabel: categoryPillLabel,
                      scoreCaption: loc.tr('risk_score_caps'),
                      enableBreathingGlow: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Display Headline + Explanation
                  Text(
                    result.label,
                    textAlign: TextAlign.center,
                    style: AppTheme.displayHero(
                      isRtl,
                      color: v3.textPrimary,
                      fontSize: isRtl ? 28 : 29,
                      height: isRtl ? 1.25 : 1.15,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    result.explanation,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: v3.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // What influenced this (Top factors)
                  if (result.topFactors.isNotEmpty) ...[
                    SectionHeader(
                      title: loc.tr('what_influenced_v3'),
                      trailingText: loc.tr('top_factors'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...result.topFactors.map(
                      (f) => FactorBar(
                        feature: f.feature,
                        value: f.value,
                        impact: f.impact,
                        detail: f.detail ?? '',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // What to do next (2 rows with 38x38dp icon boxes)
                  SectionHeader(title: loc.tr('what_to_do_next')),
                  const SizedBox(height: AppSpacing.sm),
                  AppGlassCard(
                    borderRadius: AppRadius.r24,
                    padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                    child: Column(
                      children: [
                        _NextStepRow(
                          icon: V3Icon.shield(
                            size: 19,
                            color: v3.accentVioletSoft,
                          ),
                          iconBoxColor:
                              v3.accentVioletSoft.withValues(alpha: 0.14),
                          iconBoxBorderColor:
                              v3.accentVioletSoft.withValues(alpha: 0.28),
                          text: loc.tr('next_step_doctor'),
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          child: Divider(
                            height: 1,
                            thickness: 1,
                            color: v3.borderSubtle,
                          ),
                        ),
                        _NextStepRow(
                          icon: V3Icon.flask(
                            size: 19,
                            color: v3.accentMint,
                          ),
                          iconBoxColor: v3.accentMint.withValues(alpha: 0.14),
                          iconBoxBorderColor:
                              v3.accentMint.withValues(alpha: 0.28),
                          text: loc.tr('next_step_recheck'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // How reliable is this? — ONLY shown for Sleep
                  if (isSleep) ...[
                    CollapsibleAccordionCard(
                      title: loc.tr('how_reliable_v3'),
                      leading: V3Icon.infoCircle(
                        size: 18,
                        color: v3.accentRose,
                      ),
                      badge: Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.sm + 2,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: v3.accentRose.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AppRadius.r999),
                          border: Border.all(
                            color: v3.accentRose.withValues(alpha: 0.30),
                          ),
                        ),
                        child: Text(
                          loc.tr('reliability_experimental'),
                          style: textTheme.labelSmall?.copyWith(
                            color: v3.accentRose,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius:
                                BorderRadius.circular(AppRadius.r999),
                            child: Container(
                              height: 8,
                              width: double.infinity,
                              color: v3.surfaceControl,
                              alignment: AlignmentDirectional.centerStart,
                              child: FractionallySizedBox(
                                widthFactor: 0.35,
                                child: Container(
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: v3.accentRose,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.r999),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            loc.tr('sleep_reliability_summary'),
                            style: textTheme.bodySmall?.copyWith(
                              color: v3.textBodyWarm,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '89 train / 27 test · Insomnia sensitivity: 1/6 = 16.7%. Do not rely on this estimate.',
                            style: textTheme.bodySmall?.copyWith(
                              color: v3.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // Footer: Peach Disclaimer + Done PrimaryGradientButton
                  InfoBanner(
                    variant: InfoBannerVariant.peach,
                    compact: true,
                    title: result.disclaimer.isNotEmpty
                        ? result.disclaimer
                        : loc.tr('disclaimer'),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryGradientButton(
                    label: loc.tr('done'),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextStepRow extends StatelessWidget {
  final Widget icon;
  final Color iconBoxColor;
  final Color iconBoxBorderColor;
  final String text;

  const _NextStepRow({
    required this.icon,
    required this.iconBoxColor,
    required this.iconBoxBorderColor,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: iconBoxColor,
            borderRadius: BorderRadius.circular(AppRadius.r12),
            border: Border.all(color: iconBoxBorderColor, width: 1),
          ),
          alignment: Alignment.center,
          child: icon,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            text,
            style: textTheme.bodyMedium?.copyWith(
              color: v3.textBodyWarm,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
