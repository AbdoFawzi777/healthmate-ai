class AlgorithmMetric {
  final String algorithm;
  final double testRocAuc;
  final double testAccuracy;
  final double testPrecision;
  final double testRecall;
  final double testF1;
  final double overfitGap;
  final Map<String, double> cvStats;
  final Map<String, double> nestedCv;

  AlgorithmMetric({
    required this.algorithm,
    required this.testRocAuc,
    required this.testAccuracy,
    required this.testPrecision,
    required this.testRecall,
    required this.testF1,
    required this.overfitGap,
    required this.cvStats,
    required this.nestedCv,
  });

  factory AlgorithmMetric.fromJson(Map<String, dynamic> json) {
    Map<String, double> cv = {};
    if (json['cv_repeated_5x3'] != null && json['cv_repeated_5x3'] is Map) {
      (json['cv_repeated_5x3'] as Map).forEach((k, v) {
        if (v is num) cv[k.toString()] = v.toDouble();
      });
    }

    Map<String, double> nested = {};
    if (json['nested_cv'] != null && json['nested_cv'] is Map) {
      (json['nested_cv'] as Map).forEach((k, v) {
        if (v is num) nested[k.toString()] = v.toDouble();
      });
    }

    return AlgorithmMetric(
      algorithm: json['algorithm']?.toString() ?? 'Model',
      testRocAuc: (json['test_roc_auc'] as num?)?.toDouble() ??
          (json['test_roc_auc_macro'] as num?)?.toDouble() ?? 0.0,
      testAccuracy: (json['test_accuracy'] as num?)?.toDouble() ?? 0.0,
      testPrecision: (json['test_precision'] as num?)?.toDouble() ??
          (json['test_precision_macro'] as num?)?.toDouble() ?? 0.0,
      testRecall: (json['test_recall'] as num?)?.toDouble() ??
          (json['test_recall_macro'] as num?)?.toDouble() ?? 0.0,
      testF1: (json['test_f1'] as num?)?.toDouble() ??
          (json['test_f1_macro'] as num?)?.toDouble() ?? 0.0,
      overfitGap: (json['overfit_gap_auc'] as num?)?.toDouble() ?? 0.0,
      cvStats: cv,
      nestedCv: nested,
    );
  }
}

class PerClassMetric {
  final String className;
  final double precision;
  final double recall;
  final double f1Score;
  final int support;

  PerClassMetric({
    required this.className,
    required this.precision,
    required this.recall,
    required this.f1Score,
    required this.support,
  });
}

class ModelReport {
  final String bestAlgorithm;
  final AlgorithmMetric bestMetrics;
  final List<AlgorithmMetric> allComparisons;
  final Map<String, double> featureImportances;
  final String statisticalNote;
  final String clinicalRationale;
  final Map<String, List<double>> bootstrapCis;
  final Map<String, dynamic> calibrationInfo;
  final List<PerClassMetric> perClassMetrics;
  final Map<String, dynamic>? dataIntegrity;
  final Map<String, dynamic>? recallMetrics;
  final String? reliabilityWarning;
  final Map<String, dynamic>? perClassReliability;

  ModelReport({
    required this.bestAlgorithm,
    required this.bestMetrics,
    required this.allComparisons,
    required this.featureImportances,
    required this.statisticalNote,
    required this.clinicalRationale,
    required this.bootstrapCis,
    required this.calibrationInfo,
    required this.perClassMetrics,
    this.dataIntegrity,
    this.recallMetrics,
    this.reliabilityWarning,
    this.perClassReliability,
  });

  factory ModelReport.fromJson(Map<String, dynamic> json) {
    var rawBest = json['metrics'] as Map<String, dynamic>? ?? {};
    var rawComparisons = json['all_algorithms_comparison'] as List? ?? [];
    
    Map<String, double> fiMap = {};
    if (rawBest['feature_importances'] != null) {
      (rawBest['feature_importances'] as Map<String, dynamic>).forEach((k, v) {
        if (v is num) fiMap[k] = v.toDouble();
      });
    }

    // Bootstrap CIs
    Map<String, List<double>> cis = {};
    if (rawBest['bootstrap_95_ci'] != null) {
      var rawCis = rawBest['bootstrap_95_ci'] as Map<String, dynamic>;
      rawCis.forEach((k, v) {
        if (v is List) {
          cis[k] = v.map((item) => (item as num).toDouble()).toList();
        }
      });
    }

    // Per-class metrics for sleep
    List<PerClassMetric> perClass = [];
    if (rawBest['per_class_metrics'] != null && rawBest['per_class_metrics'] is Map) {
      (rawBest['per_class_metrics'] as Map).forEach((k, v) {
        if (v is Map) {
          perClass.add(PerClassMetric(
            className: k.toString(),
            precision: (v['precision'] as num?)?.toDouble() ?? 0.0,
            recall: (v['recall'] as num?)?.toDouble() ?? 0.0,
            f1Score: (v['f1_score'] as num?)?.toDouble() ?? 0.0,
            support: (v['support'] as num?)?.toInt() ?? 0,
          ));
        }
      });
    }

    return ModelReport(
      bestAlgorithm: json['best_algorithm']?.toString() ?? 'Unknown',
      bestMetrics: AlgorithmMetric.fromJson(rawBest),
      allComparisons: rawComparisons
          .map((c) => AlgorithmMetric.fromJson(c as Map<String, dynamic>))
          .toList(),
      featureImportances: fiMap,
      statisticalNote: rawBest['statistical_note']?.toString() ?? '',
      clinicalRationale: rawBest['clinical_rationale']?.toString() ?? '',
      bootstrapCis: cis,
      calibrationInfo: rawBest['calibration'] as Map<String, dynamic>? ?? {},
      perClassMetrics: perClass,
      dataIntegrity: rawBest['data_integrity'] as Map<String, dynamic>?,
      recallMetrics: rawBest['recall_metrics'] as Map<String, dynamic>?,
      reliabilityWarning: rawBest['reliability_warning']?.toString(),
      perClassReliability: rawBest['per_class_reliability'] as Map<String, dynamic>?,
    );
  }
}
