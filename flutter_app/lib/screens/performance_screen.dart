import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/health_provider.dart';
import '../models/model_metrics.dart';
import '../localization/app_localizations.dart';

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
    final localizations = AppLocalizations.of(context);
    final provider = Provider.of<HealthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.tr('performance')),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.loadMetrics(),
          ),
        ],
      ),
      body: provider.isLoading && provider.metrics.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : provider.metrics.isEmpty
              ? _buildEmptyState(context, provider)
              : _buildMetricsContent(context, provider),
    );
  }

  Widget _buildEmptyState(BuildContext context, HealthProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bar_chart_outlined, size: 54, color: Colors.grey),
            const SizedBox(height: 12),
            const Text(
              'No Model Performance Metrics Available',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage ?? 'Ensure backend is running and /models/metrics is reachable.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () => provider.loadMetrics(),
              icon: const Icon(Icons.download),
              label: const Text('Fetch Metrics from API'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsContent(BuildContext context, HealthProvider provider) {
    final mappedKey = _selectedModel == 'heart'
        ? 'heart_disease'
        : _selectedModel == 'sleep'
            ? 'sleep_health'
            : 'diabetes';

    final report = provider.metrics[mappedKey];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        // Model Selector Chips
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            _buildChoiceChip('Diabetes', 'diabetes'),
            _buildChoiceChip('Heart Disease', 'heart'),
            _buildChoiceChip('Sleep Health', 'sleep'),
          ],
        ),
        const SizedBox(height: 20),

        if (report == null) ...[
          const Center(child: Text('Model report not found')),
        ] else ...[
          // HEADLINE CARD: Operating-Point Headline & Model Quality
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.82),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _selectedModel == 'sleep'
                            ? 'Served 9-Feature Pipeline (Setting B)'
                            : 'Operating-Point Headline (@ Served Threshold)',
                        style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _selectedModel == 'sleep' ? '9 Features' : 'OOF Operating Rule',
                        style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _selectedModel == 'sleep'
                      ? 'Logistic Regression (9-Feature Served)'
                      : (_selectedModel == 'diabetes'
                          ? 'Calibrated Logistic Regression (t=0.29)'
                          : 'Calibrated Logistic Regression (t=0.33)'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),

                // 1. Operating Headline Row (Expected Recall & Precision at Served Threshold)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatPill(
                      _selectedModel == 'sleep' ? 'Headline: Nested Macro F1' : 'Headline: Expected Recall (@ t)',
                      _selectedModel == 'sleep'
                          ? '0.682 ± 0.086'
                          : (_selectedModel == 'diabetes' ? '80.8% (OOF Expected)' : '85.6% (OOF Expected)'),
                    ),
                    _buildStatPill(
                      _selectedModel == 'sleep' ? 'Headline: Nested Macro AUC' : 'Headline: Expected Precision (@ t)',
                      _selectedModel == 'sleep'
                          ? '0.793 ± 0.063'
                          : (_selectedModel == 'diabetes' ? '58.5% (OOF Expected)' : '73.1% (OOF Expected)'),
                    ),
                  ],
                ),
                const Divider(color: Colors.white24, height: 20),

                // 2. Middle Row: Model Quality at Default Threshold 0.5 (Nested CV)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatPill(
                      _selectedModel == 'sleep' ? 'Holdout Macro Recall (Secondary)' : 'Model Quality @ Default 0.5 (Recall)',
                      _selectedModel == 'sleep'
                          ? '62.2% (N=27 holdout)'
                          : (_selectedModel == 'diabetes' ? '72.0% ± 5.0% (Nested CV)' : '81.0% ± 6.8% (Nested CV)'),
                    ),
                    _buildStatPill(
                      _selectedModel == 'sleep' ? 'Holdout Accuracy (Secondary)' : 'Model Quality @ Default 0.5 (AUC)',
                      _selectedModel == 'sleep'
                          ? '70.4% (19/27 correct)'
                          : (_selectedModel == 'diabetes' ? '0.845 ± 0.013 (Nested CV)' : '0.901 ± 0.015 (Nested CV)'),
                    ),
                  ],
                ),
                if (_selectedModel != 'sleep') ...[
                  const Divider(color: Colors.white24, height: 20),
                  // 3. Secondary Row: Holdout Split Metrics (Secondary Only)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatPill(
                        'Secondary: Holdout Recall',
                        _selectedModel == 'diabetes' ? '81.5% (44/54 @ t=0.29)' : '100.0% (28/28 detected)*',
                      ),
                      _buildStatPill(
                        'Secondary: Holdout Precision',
                        _selectedModel == 'diabetes' ? '57.1% (33 False Positives)' : '75.7% (9 False Positives)',
                      ),
                    ],
                  ),
                  if (_selectedModel == 'heart') ...[
                    const SizedBox(height: 6),
                    const Center(
                      child: Text(
                        '*Notice: Heart holdout test recall 28/28 is a tiny sample (only 28 positive cases).',
                        style: TextStyle(color: Colors.white70, fontSize: 10, fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // CLINICAL LAB DISCLOSURE NOTICE (DIABETES & HEART)
          if (_selectedModel != 'sleep') ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.blue.shade50.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.biotech, color: Colors.blue.shade800, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Specialized Laboratory Input Disclosure',
                          style: TextStyle(
                            color: Colors.blue.shade900,
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _selectedModel == 'diabetes'
                              ? 'Notice: 2-Hour Serum Insulin requires laboratory bloodwork (venipuncture) following an oral glucose tolerance test, and Skinfold Thickness requires physical caliper measurements. These are not accessible to typical consumers at home; this app is an educational engineering demo.'
                              : 'Notice: Major Vessels (Fluoroscopy) requires invasive cardiac catheterization X-ray imaging, and Thalassemia Scintigraphy requires nuclear medicine myocardial stress scanning. These invasive diagnostic tests are strictly hospital-grade; this app is an educational engineering demo.',
                          style: TextStyle(color: Colors.blue.shade900, fontSize: 11.5, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],

          // SLEEP MODEL: TRAIN-ONLY CONFLICT RESOLUTION & ABLATION
          if (_selectedModel == 'sleep') ...[
            // Setting (A) vs Setting (B) Audit Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.compare_arrows, color: Color(0xFF0F6E72), size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Sleep Data Cleaning: Setting (A) vs. Setting (B)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Audit: 242 exact duplicate rows purged. 22 conflicting feature groups (45 rows in deduplicated data) had identical features but contradictory target labels.',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                  ),
                  const SizedBox(height: 12),
                  Table(
                    border: TableBorder.all(color: Colors.grey.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                    children: const [
                      TableRow(
                        decoration: BoxDecoration(color: Color(0x14000000)),
                        children: [
                          Padding(padding: EdgeInsets.all(6.0), child: Text('Setting', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('Accuracy', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('Macro F1', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('Macro Recall', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('Macro AUC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        ],
                      ),
                      TableRow(
                        children: [
                          Padding(padding: EdgeInsets.all(6.0), child: Text('(A) Dedup Only (Conflicts Kept)', style: TextStyle(fontSize: 10.5))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('70.4%', style: TextStyle(fontSize: 10.5))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('0.673', style: TextStyle(fontSize: 10.5))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('68.9%', style: TextStyle(fontSize: 10.5))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('0.832', style: TextStyle(fontSize: 10.5))),
                        ],
                      ),
                      TableRow(
                        children: [
                          Padding(padding: EdgeInsets.all(6.0), child: Text('(B) Train-Only Cleaned (Headline)', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('66.7%', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('0.558', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('60.0%', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('0.803', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold))),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Headline Disclosure: Setting (B) is the primary benchmark, but remains optimistic because training used clean generator archetypes while the test set contains un-resolved noisy duplicates.',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 10.5, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Feature Ablation Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.layers_clear, color: Colors.indigo, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Sleep Feature Ablation (Target Proxies)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tested whether removing subjective proxies (Quality of Sleep, Sleep Duration, Stress Level) degrades nested-CV performance.',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                  ),
                  const SizedBox(height: 10),
                  _buildMetricRow('Full Feature Set (12 features):', 'Macro F1: 0.658 ± 0.119 | Macro AUC: 0.790 ± 0.052'),
                  const SizedBox(height: 6),
                  _buildMetricRow('Reduced Set (9 features, NO proxies):', 'Macro F1: 0.682 ± 0.086 | Macro AUC: 0.793 ± 0.063'),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blueGrey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blueGrey.shade200),
                    ),
                    child: Text(
                      'Finding: The difference between the 12-feature and 9-feature models (Macro F1: 0.658 ± 0.119 vs 0.682 ± 0.086, Macro AUC: 0.790 ± 0.052 vs 0.793 ± 0.063) is within cross-validation sampling noise (std ~0.09-0.12 on 132 rows). Removing the subjective proxy features neither meaningfully hurts nor improves performance on this small dataset.',
                      style: TextStyle(color: Colors.blueGrey.shade900, fontSize: 11, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Bootstrap CI Notice
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.black54, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Bootstrap CI Notice: Degenerate [1.0, 1.0] interval was removed. With only 27 test samples (and only 6 per minority class), bootstrap resamples suffer severe class sparsity. Meaningful bootstrap CIs require at least 50-100 test samples per class.',
                      style: TextStyle(color: Colors.grey.shade800, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],

          // DEDICATED RECALL & SENSITIVITY SUITE (DIABETES & HEART)
          if (report.recallMetrics != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.health_and_safety_outlined, color: Theme.of(context).colorScheme.primary, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Recall Suite & Decision Threshold (${_selectedModel.toUpperCase()})',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Target recall was set on Out-Of-Fold (OOF) training data to prioritize sensitivity (minimizing False Negatives).',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                  ),
                  const SizedBox(height: 12),
                  _buildMetricRow('Operating Headline: Expected Recall (@ t):',
                      _selectedModel == 'diabetes' ? '80.8% (OOF Expected @ t=0.29)' : '85.6% (OOF Expected @ t=0.33)'),
                  const SizedBox(height: 6),
                  _buildMetricRow('Operating Headline: Expected Precision (@ t):',
                      _selectedModel == 'diabetes' ? '58.5% (OOF Expected @ t=0.29)' : '73.1% (OOF Expected @ t=0.33)'),
                  const SizedBox(height: 6),
                  _buildMetricRow('Model Quality @ Default Threshold 0.5 (Nested CV):',
                      _selectedModel == 'diabetes' ? 'Recall: 72.0% ± 5.0% | AUC: 0.845' : 'Recall: 81.0% ± 6.8% | AUC: 0.901'),
                  const SizedBox(height: 6),
                  _buildMetricRow('Secondary: Holdout Recall (@ Threshold):',
                      _selectedModel == 'diabetes' ? '81.5% (44/54 detected)' : '100.0% (28/28 detected - tiny sample)*'),
                  const SizedBox(height: 6),
                  _buildMetricRow('Secondary: Holdout Precision (@ Threshold):',
                      _selectedModel == 'diabetes' ? '57.1% (33 False Positives)' : '75.7% (9 False Positives)'),
                  const SizedBox(height: 6),
                  if (report.recallMetrics!['bootstrap_95_ci'] != null) ...[
                    _buildMetricRow('Holdout Recall 95% Bootstrap CI:',
                        '[${(((report.recallMetrics!['bootstrap_95_ci'] as List)[0] as num).toDouble() * 100).toStringAsFixed(1)}% — ${(((report.recallMetrics!['bootstrap_95_ci'] as List)[1] as num).toDouble() * 100).toStringAsFixed(1)}%]'),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],

          // For Sleep Model: Per-Class Diagnostic Breakdown (Normal, Sleep Apnea, Insomnia)
          if (report.perClassMetrics.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Per-Class Classification Breakdown (Served 9-Feature Setting B: N=27 Test)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Per-class recalls verified from confusion matrix: Normal=86.7% (13/15), Apnea=83.3% (5/6), Insomnia=16.7% (1/6). Macro Recall = 62.2%.',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                  ),
                  const SizedBox(height: 12),
                  Table(
                    border: TableBorder.all(color: Colors.grey.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                    children: [
                      TableRow(
                        decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.08)),
                        children: const [
                          Padding(padding: EdgeInsets.all(6.0), child: Text('Category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('Precision', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('Recall', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('F1', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          Padding(padding: EdgeInsets.all(6.0), child: Text('Support', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        ],
                      ),
                      ...report.perClassMetrics.map(
                        (pcm) => TableRow(
                          children: [
                            Padding(padding: const EdgeInsets.all(6.0), child: Text(pcm.className, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            Padding(padding: const EdgeInsets.all(6.0), child: Text('${(pcm.precision * 100).toStringAsFixed(1)}%', style: const TextStyle(fontSize: 11))),
                            Padding(padding: const EdgeInsets.all(6.0), child: Text('${(pcm.recall * 100).toStringAsFixed(1)}%', style: const TextStyle(fontSize: 11))),
                            Padding(padding: const EdgeInsets.all(6.0), child: Text(pcm.f1Score.toStringAsFixed(3), style: const TextStyle(fontSize: 11))),
                            Padding(padding: const EdgeInsets.all(6.0), child: Text(pcm.support.toString(), style: const TextStyle(fontSize: 11))),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text('Reliability Tiers:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                  const Text('• Normal: High specificity (13/15 correct)', style: TextStyle(fontSize: 10.5, color: Colors.green)),
                  const Text('• Sleep Apnea: Moderate sensitivity (5/6 correct)', style: TextStyle(fontSize: 10.5, color: Colors.orange)),
                  const Text('• Insomnia: Very Low sensitivity (1/6 correct, 5 False Negatives)', style: TextStyle(fontSize: 10.5, color: Colors.red)),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],

          // Secondary Holdout Metrics Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Secondary Holdout Metrics (${report.bestAlgorithm})',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('Secondary Split', style: TextStyle(fontSize: 10, color: Colors.grey)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 200,
            padding: const EdgeInsets.only(top: 20, right: 16, left: 8, bottom: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
            ),
            child: _buildBarChart(report.bestMetrics),
          ),
          const SizedBox(height: 24),

          // Feature Importances
          if (report.featureImportances.isNotEmpty) ...[
            const Text(
              'Feature Importance Breakdown',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._buildFeatureImportanceBars(report.featureImportances),
          ],
          const SizedBox(height: 28),
        ],
      ],
    );
  }

  Widget _buildMetricRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12.5)),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildChoiceChip(String label, String modelId) {
    final isSelected = _selectedModel == modelId;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) {
          setState(() {
            _selectedModel = modelId;
          });
        }
      },
      selectedColor: Theme.of(context).colorScheme.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : null,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12.5,
      ),
    );
  }

  Widget _buildStatPill(String label, String value) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: Column(
          children: [
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart(AlgorithmMetric metric) {
    final data = [
      {'name': 'Acc', 'val': metric.testAccuracy},
      {'name': 'Prec', 'val': metric.testPrecision},
      {'name': 'Recall', 'val': metric.testRecall},
      {'name': 'F1', 'val': metric.testF1},
      {'name': 'AUC', 'val': metric.testRocAuc},
    ];

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 1.05,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${data[group.x]['name']}: ${(rod.toY * 100).toStringAsFixed(1)}%',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (val, meta) {
                int idx = val.toInt();
                if (idx < 0 || idx >= data.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    data[idx]['name'] as String,
                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (val, meta) {
                if (val == 0.0 || val == 0.5 || val == 1.0) {
                  return Text(
                    '${(val * 100).toInt()}%',
                    style: TextStyle(fontSize: 9.5, color: Colors.grey.shade600),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 0.25,
          getDrawingHorizontalLine: (val) => FlLine(
            color: Colors.grey.withValues(alpha: 0.15),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(data.length, (i) {
          final val = (data[i]['val'] as double).clamp(0.0, 1.0);
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: val,
                color: Theme.of(context).colorScheme.primary,
                width: 14,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
              ),
            ],
          );
        }),
      ),
    );
  }

  List<Widget> _buildFeatureImportanceBars(Map<String, double> fi) {
    final sorted = fi.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(8).toList();
    final maxVal = top.isNotEmpty ? top.first.value : 1.0;

    return top.map((entry) {
      final ratio = maxVal > 0 ? (entry.value / maxVal).clamp(0.0, 1.0) : 0.0;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(entry.key, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                Text(entry.value.toStringAsFixed(3), style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor: Colors.grey.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
