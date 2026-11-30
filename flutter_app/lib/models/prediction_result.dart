class TopFactor {
  final String feature;
  final String value;
  final String impact;
  final String? detail;

  TopFactor({
    required this.feature,
    required this.value,
    required this.impact,
    this.detail,
  });

  factory TopFactor.fromJson(Map<String, dynamic> json) {
    return TopFactor(
      feature: json['feature']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
      impact: json['impact']?.toString() ?? 'Moderate',
      detail: json['detail']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'feature': feature,
    'value': value,
    'impact': impact,
    'detail': detail,
  };
}

class PredictionResult {
  final String id;
  final String model;
  final int prediction;
  final String label;
  final String? predictedCategory;
  final double probability;
  final double riskScore;
  final String riskLevel;
  final String explanation;
  final List<TopFactor> topFactors;
  final String disclaimer;
  final DateTime timestamp;
  final Map<String, dynamic>? rawInputs;

  PredictionResult({
    required this.id,
    required this.model,
    required this.prediction,
    required this.label,
    this.predictedCategory,
    required this.probability,
    required this.riskScore,
    required this.riskLevel,
    required this.explanation,
    required this.topFactors,
    required this.disclaimer,
    required this.timestamp,
    this.rawInputs,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json, {Map<String, dynamic>? inputs}) {
    var rawFactors = json['top_factors'] as List? ?? [];
    List<TopFactor> factors = rawFactors
        .map((f) => TopFactor.fromJson(f as Map<String, dynamic>))
        .toList();

    double score = 0.0;
    if (json['risk_score'] != null) {
      score = (json['risk_score'] as num).toDouble();
    } else if (json['confidence_percentage'] != null) {
      score = (json['confidence_percentage'] as num).toDouble();
    } else if (json['probability'] != null) {
      score = (json['probability'] as num).toDouble() * 100.0;
    }

    return PredictionResult(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      model: json['model']?.toString() ?? 'unknown',
      prediction: (json['prediction'] as num?)?.toInt() ?? 0,
      label: json['label']?.toString() ?? 'Assessment complete',
      predictedCategory: json['predicted_category']?.toString(),
      probability: (json['probability'] as num?)?.toDouble() ?? 0.0,
      riskScore: score,
      riskLevel: json['risk_level']?.toString() ?? 'Low',
      explanation: json['explanation']?.toString() ?? 'Model estimate based on statistical markers.',
      topFactors: factors,
      disclaimer: json['disclaimer']?.toString() ?? 'This is not a medical diagnosis. Consult a doctor.',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      rawInputs: inputs ?? (json['raw_inputs'] as Map<String, dynamic>?),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'model': model,
    'prediction': prediction,
    'label': label,
    'predicted_category': predictedCategory,
    'probability': probability,
    'risk_score': riskScore,
    'risk_level': riskLevel,
    'explanation': explanation,
    'top_factors': topFactors.map((f) => f.toJson()).toList(),
    'disclaimer': disclaimer,
    'timestamp': timestamp.toIso8601String(),
    'raw_inputs': rawInputs,
  };
}
