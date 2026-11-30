import 'package:flutter/material.dart';
import '../models/prediction_result.dart';
import '../localization/app_localizations.dart';
import '../theme/design_tokens.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/factor_bar.dart';
import '../widgets/info_banner.dart';
import '../widgets/risk_gauge.dart';
import '../widgets/section_header.dart';

class ResultScreen extends StatelessWidget {
  final PredictionResult result;

  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isSleep = result.model == 'sleep' || result.model == 'sleep_health';

    final riskLevelLabel = switch (result.riskLevel.toLowerCase()) {
      'high' => loc.tr('risk_high'),
      'medium' => loc.tr('risk_medium'),
      _ => loc.tr('risk_low'),
    };

    return Scaffold(
      appBar: AppBar(title: Text(loc.tr('result_title'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Hero RiskGauge Card
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            child: Column(
              children: [
                RiskGauge(
                  riskScore: result.riskScore,
                  riskLevel: result.riskLevel,
                  riskLevelLabel: riskLevelLabel,
                  scoreCaption: loc.tr('risk_score'),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  result.label,
                  style: textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  result.explanation,
                  style: textTheme.bodyMedium?.copyWith(color: c.onSurfaceMuted),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Collapsible Sleep Reliability Card (replaces long red box)
          if (isSleep) ...[
            AppCard(
              padding: EdgeInsets.zero,
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  leading: Icon(Icons.warning_amber_rounded, color: c.riskMedium),
                  title: Text(loc.tr('how_reliable'), style: textTheme.titleMedium),
                  subtitle: Text(
                    loc.tr('sleep_reliability_summary'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            child: LinearProgressIndicator(
                              value: 0.35,
                              minHeight: 8,
                              backgroundColor: c.surfaceVariant,
                              valueColor: AlwaysStoppedAnimation<Color>(c.riskMedium),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Text(
                          'Low (Experimental)',
                          style: textTheme.labelSmall?.copyWith(color: c.riskMedium),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Trained on 89 resolved synthetic records and evaluated on 27 holdout test samples (Insomnia sensitivity: 1/6 = 16.7%). Do not rely on this estimate.',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // What influenced this result (Horizontal FactorBars)
          if (result.topFactors.isNotEmpty) ...[
            SectionHeader(title: loc.tr('what_influenced')),
            const SizedBox(height: AppSpacing.sm),
            ...result.topFactors.map(
              (f) => FactorBar(
                feature: f.feature,
                value: f.value,
                impact: f.impact,
                detail: f.detail ?? '',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],

          // What to do next
          SectionHeader(title: loc.tr('what_to_do_next')),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.medical_information_outlined, color: c.primary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    loc.tr('next_steps_body'),
                    style: textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Compact visible medical disclaimer (mandatory on every prediction screen)
          InfoBanner(
            variant: InfoBannerVariant.warning,
            compact: true,
            title: result.disclaimer.isNotEmpty
                ? result.disclaimer
                : loc.tr('disclaimer'),
          ),
          const SizedBox(height: AppSpacing.xl),

          PrimaryButton(
            label: loc.tr('run_another_test'),
            icon: Icons.refresh_rounded,
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
