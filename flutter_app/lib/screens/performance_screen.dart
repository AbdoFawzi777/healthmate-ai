import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../localization/app_localizations.dart';
import '../models/model_metrics.dart';
import '../providers/health_provider.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import '../widgets/ambient_scaffold.dart';
import '../widgets/app_card.dart';
import '../widgets/info_banner.dart';
import '../widgets/segmented_tabs.dart';
import '../widgets/stat_tile.dart';
import '../widgets/state_views.dart';
import '../widgets/v3_icons.dart';
import '../widgets/waffle_grid.dart';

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
    final v3 = AppV3Tokens.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final textTheme = Theme.of(context).textTheme;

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
                AppSpacing.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.tr('model_report'),
                          style: AppTheme.displayHero(
                            isRtl,
                            fontSize: 34,
                            height: isRtl ? 1.25 : 1.1,
                            color: v3.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          loc.tr('perf_plain_intro'),
                          style: textTheme.bodyMedium?.copyWith(
                            color: v3.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Semantics(
                    button: true,
                    label: loc.tr('retry'),
                    child: Material(
                      color: v3.surfaceControl,
                      shape: CircleBorder(
                        side: BorderSide(color: v3.borderControl, width: 1),
                      ),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => provider.loadMetrics(),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Icon(
                            Icons.refresh_rounded,
                            size: 20,
                            color: v3.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: provider.isLoading && provider.metrics.isEmpty
                  ? ListView(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.screenHorizontal,
                        AppSpacing.xs,
                        AppSpacing.screenHorizontal,
                        118,
                      ),
                      children: [
                        if (provider.isWakingUp) ...[
                          InfoBanner(
                            variant: InfoBannerVariant.peach,
                            title: loc.tr('waking_server_title'),
                            subtitle: loc.tr('waking_server_body'),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        const SkeletonLoader(height: 52),
                        const SizedBox(height: AppSpacing.lg),
                        const SkeletonLoader(height: 260),
                        const SizedBox(height: AppSpacing.md),
                        const SkeletonLoader(height: 100),
                      ],
                    )
                  : provider.metrics.isEmpty
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(bottom: 118),
                          child: ErrorState(
                            title: loc.tr('server_error'),
                            message: provider.errorMessage ??
                                "Can't reach the server.",
                            technicalDetails: provider.technicalErrorDetails,
                            retryLabel: loc.tr('retry'),
                            detailsLabel: loc.tr('details'),
                            onRetry: () => provider.loadMetrics(),
                          ),
                        )
                      : _buildContent(context, provider, loc, v3, isRtl),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    HealthProvider provider,
    AppLocalizations loc,
    AppV3Tokens v3,
    bool isRtl,
  ) {
    final textTheme = Theme.of(context).textTheme;

    final mappedKey = _selectedModel == 'heart'
        ? 'heart_disease'
        : _selectedModel == 'sleep'
            ? 'sleep_health'
            : 'diabetes';
    final report = provider.metrics[mappedKey];

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenHorizontal,
        AppSpacing.xs,
        AppSpacing.screenHorizontal,
        118,
      ),
      children: [
        SegmentedTabs<String>(
          selected: _selectedModel,
          onChanged: (val) => setState(() => _selectedModel = val),
          items: [
            SegmentedTabItem(
              value: 'diabetes',
              label: isRtl ? 'السكري' : 'Diabetes',
            ),
            SegmentedTabItem(
              value: 'heart',
              label: isRtl ? 'القلب' : 'Heart',
            ),
            SegmentedTabItem(
              value: 'sleep',
              label: isRtl ? 'النوم' : 'Sleep',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (report == null)
          EmptyState(
            icon: Icons.analytics_outlined,
            title: isRtl ? 'لا يتوفر تقرير' : 'No report available',
            subtitle: isRtl
                ? 'حدّث الصفحة لجلب مقاييس الأداء من الخادم.'
                : 'Refresh to fetch metrics from the API.',
            actionLabel: loc.tr('retry'),
            onAction: () => provider.loadMetrics(),
          )
        else ...[
          _buildWaffleHeroCard(context, report, loc, v3, textTheme, isRtl),
          const SizedBox(height: AppSpacing.md),
          _buildKpiRow(report, v3, isRtl),
          const SizedBox(height: AppSpacing.md),
          InfoBanner(
            variant: InfoBannerVariant.peach,
            title: _limitationTitle(isRtl),
            subtitle: _limitationSubtitle(isRtl),
          ),
          const SizedBox(height: AppSpacing.md),
          CollapsibleAccordionCard(
            title: loc.tr('technical_details'),
            leading: V3Icon.flask(color: v3.accentLavender, size: 18),
            child: _buildTechnicalDetails(context, report, v3, textTheme, isRtl),
          ),
        ],
      ],
    );
  }

  Widget _buildWaffleHeroCard(
    BuildContext context,
    ModelReport report,
    AppLocalizations loc,
    AppV3Tokens v3,
    TextTheme textTheme,
    bool isRtl,
  ) {
    final m = report.bestMetrics;
    final bool isSleep = _selectedModel == 'sleep';
    final bool isHeart = _selectedModel == 'heart';

    final Color activeColor = isSleep
        ? v3.accentVioletSoft
        : isHeart
            ? v3.accentRose
            : v3.accentMint;

    final double primaryMetric = isSleep ? m.testAccuracy : m.testRecall;
    final int score = (primaryMetric * 100).round().clamp(0, 100);

    final String reliabilityLabel = isSleep
        ? loc.tr('reliability_experimental')
        : isHeart
            ? loc.tr('reliability_good')
            : loc.tr('reliability_fair');

    final Color reliabilityColor = isSleep
        ? v3.accentRose
        : isHeart
            ? v3.accentMint
            : v3.accentLavender;

    final String cardTitle = isSleep
        ? (isRtl ? 'دقة تصنيف النوم' : 'Overall sleep accuracy')
        : isHeart
            ? (isRtl ? 'حالات القلب المكتشفة' : 'At-risk heart cases caught')
            : (isRtl ? 'حالات السكري المكتشفة' : 'At-risk diabetes cases caught');

    final String caption = isSleep
        ? (isRtl
            ? 'تم التحقق من النموذج على ٢٧ عينة اختبارية؛ حساسية الأرق لا تزال محدودة.'
            : 'Validated on 27 holdout records; Insomnia sensitivity remains limited.')
        : isHeart
            ? (isRtl
                ? 'من كل ١٠٠ حالة محتملة، يلتقط النموذج حوالي $score حالة في الاختبار المرجعي.'
                : 'Out of 100 at-risk cases, this model flags roughly $score on holdout evaluation.')
            : (isRtl
                ? 'من كل ١٠٠ حالة محتملة، يلتقط النموذج حوالي $score حالة في الاختبار المرجعي.'
                : 'Out of 100 at-risk cases, this model flags roughly $score on holdout evaluation.');

    return AppGlassCard(
      borderRadius: AppRadius.r26,
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  cardTitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: v3.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Semantics(
                label: '${loc.tr('reliability')}: $reliabilityLabel',
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.sm + 4,
                    vertical: AppSpacing.xs + 1,
                  ),
                  decoration: BoxDecoration(
                    color: reliabilityColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.r999),
                    border: Border.all(
                      color: reliabilityColor.withValues(alpha: 0.35),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    '${loc.tr('reliability')}: $reliabilityLabel',
                    style: textTheme.labelSmall?.copyWith(
                      color: reliabilityColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: WaffleGrid(
              filledCount: score,
              activeColor: activeColor,
              semanticLabel: '$score ${loc.tr('out_of_100')}',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '$score',
                  style: AppTheme.metricHero(
                    fontSize: 54,
                    color: v3.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                loc.tr('out_of_100'),
                style: textTheme.bodyMedium?.copyWith(
                  color: v3.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            caption,
            style: textTheme.bodyMedium?.copyWith(
              color: v3.textBodyWarm,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiRow(ModelReport report, AppV3Tokens v3, bool isRtl) {
    final m = report.bestMetrics;

    if (_selectedModel == 'sleep') {
      final insomniaMetric = report.perClassMetrics
          .where((p) => p.className.toLowerCase().contains('insomnia'))
          .firstOrNull;
      final insomniaVal = insomniaMetric != null
          ? '${(insomniaMetric.recall * 100).toStringAsFixed(1)}%'
          : '${(m.testF1 * 100).toStringAsFixed(1)}%';

      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: StatTile(
                value: '${(m.testAccuracy * 100).toStringAsFixed(1)}%',
                label: isRtl ? 'الدقة الكلية' : 'Accuracy',
                valueColor: v3.accentVioletSoft,
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            Expanded(
              child: StatTile(
                value: '${(m.testRecall * 100).toStringAsFixed(1)}%',
                label: isRtl ? 'متوسط الاستدعاء' : 'Macro recall',
                valueColor: v3.accentMint,
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            Expanded(
              child: StatTile(
                value: insomniaVal,
                label: isRtl ? 'الأرق' : 'Insomnia',
                valueColor: v3.accentRose,
              ),
            ),
          ],
        ),
      );
    }

    final primaryAccent =
        _selectedModel == 'heart' ? v3.accentRose : v3.accentMint;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: StatTile(
              value: '${(m.testRecall * 100).toStringAsFixed(1)}%',
              label: isRtl ? 'الاستدعاء' : 'Recall',
              valueColor: primaryAccent,
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: StatTile(
              value: '${(m.testPrecision * 100).toStringAsFixed(1)}%',
              label: isRtl ? 'الدقة' : 'Precision',
              valueColor: v3.accentLavender,
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: StatTile(
              value: m.testRocAuc.toStringAsFixed(3),
              label: 'AUC',
              valueColor: v3.accentPeach,
            ),
          ),
        ],
      ),
    );
  }

  String _limitationTitle(bool isRtl) {
    if (_selectedModel == 'sleep') {
      return isRtl
          ? 'نموذج نوم تجريبي (٩ خصائص)'
          : 'Experimental 9-feature Sleep model';
    }
    return isRtl
        ? 'يتطلب قياسات سريرية متخصصة'
        : 'Specialized clinical inputs required';
  }

  String _limitationSubtitle(bool isRtl) {
    if (_selectedModel == 'sleep') {
      return isRtl
          ? 'تم التدريب على ٨٩ سجلاً اصطناعياً والاختبار على ٢٧ عينة. التقدير تعليمي وليس تشخيصاً.'
          : 'Trained on 89 synthetic records and tested on 27 samples (limited Insomnia sensitivity). Educational demo only.';
    }
    if (_selectedModel == 'heart') {
      return isRtl
          ? 'تتطلب بعض المدخلات مثل التنظير التألقي واختبار الثلاسيميا فحوصات مستشفى متخصصة.'
          : 'Fluoroscopy (ca) and Thalassemia scan require hospital imaging. This app is an educational demo.';
    }
    return isRtl
        ? 'يتطلب الأنسولين وسماكة الجلد فحوصات مخبرية أو قياسات سريرية دقيقة. هذا التطبيق للعرض التعليمي فقط.'
        : '2-Hour Serum Insulin and Skinfold Thickness require lab bloodwork or caliper tests. Educational demo only.';
  }

  Widget _buildTechnicalDetails(
    BuildContext context,
    ModelReport report,
    AppV3Tokens v3,
    TextTheme textTheme,
    bool isRtl,
  ) {
    final m = report.bestMetrics;
    final rows = <(String, String)>[
      (
        isRtl ? 'الخوارزمية المعتمدة' : 'Best algorithm',
        report.bestAlgorithm,
      ),
      (
        isRtl ? 'دقة الاختبار المرجعي' : 'Holdout accuracy',
        '${(m.testAccuracy * 100).toStringAsFixed(1)}%',
      ),
      (
        isRtl ? 'معامل F1 / الاستدعاء' : 'Holdout F1 / Recall',
        '${(m.testF1 * 100).toStringAsFixed(1)}% · ${(m.testRecall * 100).toStringAsFixed(1)}%',
      ),
      (
        isRtl ? 'فجوة فرط التخصيص (AUC)' : 'Overfit gap (AUC)',
        m.overfitGap.toStringAsFixed(3),
      ),
    ];

    final chartColor = _selectedModel == 'sleep'
        ? v3.accentVioletSoft
        : _selectedModel == 'heart'
            ? v3.accentRose
            : v3.accentMint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < rows.length; i++) ...[
          _kvRow(rows[i].$1, rows[i].$2, v3, textTheme),
          if (i < rows.length - 1)
            Divider(height: 1, thickness: 1, color: v3.borderSubtle),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(
          isRtl ? 'مقارنة أداء الاختبار المرجعي' : 'Holdout comparison',
          style: textTheme.titleSmall?.copyWith(
            color: v3.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 190,
          child: _buildChart(m, v3, chartColor, textTheme),
        ),
      ],
    );
  }

  Widget _kvRow(
    String label,
    String val,
    AppV3Tokens v3,
    TextTheme textTheme,
  ) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.sm + 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(color: v3.textSecondary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                val,
                textAlign: TextAlign.end,
                style: textTheme.labelLarge?.copyWith(
                  color: v3.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(
    AlgorithmMetric m,
    AppV3Tokens v3,
    Color barColor,
    TextTheme textTheme,
  ) {
    final vals = [
      ('Acc', m.testAccuracy),
      ('Prec', m.testPrecision),
      ('Rec', m.testRecall),
      ('F1', m.testF1),
      ('AUC', m.testRocAuc),
    ];

    return Directionality(
      textDirection: TextDirection.ltr,
      child: BarChart(
        BarChartData(
          maxY: 1.0,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 0.25,
            getDrawingHorizontalLine: (v) =>
                FlLine(color: v3.borderSubtle, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                interval: 0.25,
                getTitlesWidget: (v, _) => Text(
                  '${(v * 100).toInt()}%',
                  style: textTheme.labelSmall?.copyWith(
                    color: v3.textSecondary,
                  ),
                ),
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
                    child: Text(
                      vals[i].$1,
                      style: textTheme.labelSmall?.copyWith(
                        color: v3.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
                  color: barColor,
                  width: 20,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.sm),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
