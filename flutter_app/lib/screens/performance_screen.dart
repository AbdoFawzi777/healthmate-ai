import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/health_provider.dart';
import '../models/model_metrics.dart';
import '../localization/app_localizations.dart';
import '../theme/design_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/info_banner.dart';
import '../widgets/section_header.dart';
import '../widgets/segmented_tabs.dart';
import '../widgets/stat_tile.dart';
import '../widgets/state_views.dart';

class PerformanceScreen extends StatefulWidget {
  const PerformanceScreen({super.key});

  @override
  State<PerformanceScreen> createState() => _PerformanceScreenState();
}

class _PerformanceScreenState extends State<PerformanceScreen> {
  String _selectedModel = 'diabetes';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<HealthProvider>(context, listen: false);
      if (provider.metrics.isEmpty) {
        provider.loadMetrics();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final provider = Provider.of<HealthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.tr('perf_title')),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => provider.loadMetrics(),
          ),
        ],
      ),
      body: provider.isLoading && provider.metrics.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: const [
                SkeletonLoader(height: 48),
                SizedBox(height: AppSpacing.lg),
                SkeletonLoader(height: 180),
                SizedBox(height: AppSpacing.md),
                SkeletonLoader(height: 120),
              ],
            )
          : provider.metrics.isEmpty
              ? ErrorState(
                  title: loc.tr('server_error'),
                  message: provider.errorMessage ?? "Can't reach the server.",
                  technicalDetails: provider.technicalErrorDetails,
                  retryLabel: loc.tr('retry'),
                  detailsLabel: loc.tr('details'),
                  onRetry: () => provider.loadMetrics(),
                )
              : _buildContent(context, provider, loc),
    );
  }

  Widget _buildContent(
    BuildContext context,
    HealthProvider provider,
    AppLocalizations loc,
  ) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    final mappedKey = _selectedModel == 'heart'
        ? 'heart_disease'
        : _selectedModel == 'sleep'
            ? 'sleep_health'
            : 'diabetes';
    final report = provider.metrics[mappedKey];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // Single-line SegmentedTabs (zero wrapping!)
        SegmentedTabs<String>(
          selected: _selectedModel,
          onChanged: (val) => setState(() => _selectedModel = val),
          items: const [
            SegmentedTabItem(value: 'diabetes', label: 'Diabetes'),
            SegmentedTabItem(value: 'heart', label: 'Heart'),
            SegmentedTabItem(value: 'sleep', label: 'Sleep'),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        if (report == null)
          EmptyState(
            icon: Icons.analytics_outlined,
            title: 'No report available',
            subtitle: 'Refresh to fetch metrics from the API.',
            actionLabel: loc.tr('retry'),
            onAction: () => provider.loadMetrics(),
          )
        else ...[
          // END-USER PLAIN-LANGUAGE REPORT CARD FIRST
          _buildPlainLanguageCard(context, loc, c, textTheme),
          const SizedBox(height: AppSpacing.md),

          // Lab Disclosure / Sleep Reliability Notice
          if (_selectedModel != 'sleep')
            InfoBanner(
              variant: InfoBannerVariant.info,
              title: 'Specialized clinical inputs required',
              subtitle: _selectedModel == 'diabetes'
                  ? '2-Hour Serum Insulin and Skinfold Thickness require lab bloodwork or caliper tests. This app is an educational demo.'
                  : 'Fluoroscopy (ca) and Thalassemia scan require specialized hospital imaging. This app is an educational demo.',
            )
          else
            InfoBanner(
              variant: InfoBannerVariant.warning,
              title: 'Experimental 9-feature Sleep model',
              subtitle:
                  'Trained on 89 synthetic records and tested on 27 samples (Insomnia sensitivity: 1/6 = 16.7%).',
            ),
          const SizedBox(height: AppSpacing.lg),

          // EXPANDABLE TECHNICAL DETAILS (OOF, Nested CV, Holdout, Charts)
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
                leading: Icon(Icons.science_outlined, color: c.primary),
                title: Text(loc.tr('technical_details'), style: textTheme.titleMedium),
                subtitle: Text(
                  _selectedModel == 'sleep'
                      ? 'Nested CV, Setting (A) vs (B), Feature Ablation'
                      : 'OOF Threshold, Nested CV (@ 0.5), Holdout & Charts',
                  style: textTheme.bodySmall,
                ),
                children: [
                  _buildTechnicalDetails(context, report, c, textTheme),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ],
    );
  }

  Widget _buildPlainLanguageCard(
    BuildContext context,
    AppLocalizations loc,
    AppColors c,
    TextTheme textTheme,
  ) {
    if (_selectedModel == 'sleep') {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sleep Pattern Model (9 Features)', style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(loc.tr('perf_plain_intro'), style: textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    value: '13 / 15',
                    label: 'Normal sleep identified correctly',
                    valueColor: c.riskLow,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: StatTile(
                    value: '5 / 6',
                    label: 'Sleep Apnea cases flagged',
                    valueColor: c.riskMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            StatTile(
              value: '1 / 6 (16.7%)',
              label: 'Insomnia sensitivity on 27 test cases (weak)',
              valueColor: c.riskHigh,
            ),
          ],
        ),
      );
    }

    final isDiab = _selectedModel == 'diabetes';
    final caught = isDiab ? '~81 of 100' : '~86 of 100';
    final falseAlarms = isDiab ? '~42 of 100' : '~27 of 100';
    final threshold = isDiab ? '0.29' : '0.33';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isDiab ? 'Diabetes Screening Report Card' : 'Heart Screening Report Card',
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Expected out-of-fold performance at served threshold t=$threshold:',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  value: caught,
                  label: 'At-risk cases caught (Recall)',
                  valueColor: c.riskLow,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: StatTile(
                  value: falseAlarms,
                  label: 'False alarms per 100 flagged',
                  valueColor: c.riskMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTechnicalDetails(
    BuildContext context,
    ModelReport report,
    AppColors c,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_selectedModel != 'sleep') ...[
          _kvRow('Operating Recall (OOF)', _selectedModel == 'diabetes' ? '80.8% (@ t=0.29)' : '85.6% (@ t=0.33)', textTheme),
          _kvRow('Operating Precision (OOF)', _selectedModel == 'diabetes' ? '58.5%' : '73.1%', textTheme),
          const Divider(),
          _kvRow('Quality @ default 0.5 (Nested CV Recall)', _selectedModel == 'diabetes' ? '72.0% ± 5.0%' : '81.0% ± 6.8%', textTheme),
          _kvRow('Quality @ default 0.5 (Nested CV AUC)', _selectedModel == 'diabetes' ? '0.845 ± 0.013' : '0.901 ± 0.015', textTheme),
          const Divider(),
          _kvRow('Secondary Holdout Recall', _selectedModel == 'diabetes' ? '81.5% (44/54)' : '100.0% (28/28, tiny sample)', textTheme),
          _kvRow('Secondary Holdout Precision', _selectedModel == 'diabetes' ? '57.1% (33 FP)' : '75.7% (9 FP)', textTheme),
        ] else ...[
          _kvRow('Served Model', '9-Feature Logistic Regression (Setting B)', textTheme),
          _kvRow('Nested CV Macro F1 (9 feat)', '0.682 ± 0.086', textTheme),
          _kvRow('Nested CV Macro AUC (9 feat)', '0.793 ± 0.063', textTheme),
          _kvRow('Ablation (12 feat vs 9 feat)', 'Within fold noise (std ~0.09–0.12)', textTheme),
          _kvRow('Secondary Holdout (N=27)', 'Acc 70.4% | Macro Recall 62.2%', textTheme),
        ],
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(title: 'Secondary Holdout Chart'),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 190,
          child: _buildChart(report.bestMetrics, c, textTheme),
        ),
      ],
    );
  }

  Widget _kvRow(String label, String val, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: textTheme.bodySmall)),
          const SizedBox(width: AppSpacing.sm),
          Text(val, style: textTheme.labelLarge),
        ],
      ),
    );
  }

  Widget _buildChart(AlgorithmMetric m, AppColors c, TextTheme textTheme) {
    final vals = [
      ('Acc', m.testAccuracy),
      ('Prec', m.testPrecision),
      ('Rec', m.testRecall),
      ('F1', m.testF1),
      ('AUC', m.testRocAuc),
    ];

    return BarChart(
      BarChartData(
        maxY: 1.0,
        alignment: BarChartAlignment.spaceAround,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 0.25,
          getDrawingHorizontalLine: (v) =>
              FlLine(color: c.outline.withValues(alpha: 0.4), strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              interval: 0.25,
              getTitlesWidget: (v, _) =>
                  Text('${(v * 100).toInt()}%', style: textTheme.labelSmall),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= vals.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(vals[i].$1, style: textTheme.labelSmall),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(vals.length, (i) {
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: vals[i].$2.clamp(0.0, 1.0),
                color: c.primary,
                width: 20,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.sm),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
