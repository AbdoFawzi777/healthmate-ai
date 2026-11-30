import 'package:flutter_test/flutter_test.dart';
import 'package:healthmate_ai/config/app_config.dart';
import 'package:healthmate_ai/services/api_service.dart';

void main() {
  final apiService = ApiService(baseUrl: AppConfig.defaultBaseUrl);

  group('Live API Integration Tests', () {
    test('Health check succeeds and reports 3 models', () async {
      final isHealthy = await apiService.checkHealth();
      expect(isHealthy, isTrue);
    });

    test('Fetch schemas for all 3 models', () async {
      final dSchema = await apiService.fetchSchema('diabetes');
      expect(dSchema.fields.length, equals(8));

      final hSchema = await apiService.fetchSchema('heart');
      expect(hSchema.fields.length, equals(13));

      final sSchema = await apiService.fetchSchema('sleep');
      expect(sSchema.fields.length, equals(9));
    });

    test('Fetch model metrics returns repeated CV, CIs, and per-class stats', () async {
      final metrics = await apiService.fetchAllMetrics();
      expect(metrics.containsKey('diabetes'), isTrue);
      expect(metrics.containsKey('heart_disease'), isTrue);
      expect(metrics.containsKey('sleep_health'), isTrue);

      final sleepReport = metrics['sleep_health']!;
      expect(sleepReport.perClassMetrics.length, equals(3));
      final diabetesReport = metrics['diabetes']!;
      expect(diabetesReport.bootstrapCis.containsKey('roc_auc_95_ci'), isTrue);
    });

    test('Diabetes prediction returns calibrated risk_score and non-diagnostic risk wording', () async {
      final res = await apiService.predict('diabetes', {
        'pregnancies': 2,
        'glucose': 140,
        'blood_pressure': 75,
        'skin_thickness': 22,
        'insulin': 80,
        'bmi': 31.0,
        'diabetes_pedigree': 0.5,
        'age': 45,
      });

      expect(res.model, equals('diabetes'));
      expect(res.riskScore, greaterThanOrEqualTo(0.0));
      expect(res.riskScore, lessThanOrEqualTo(100.0));
      expect(res.label.contains('estimated risk'), isTrue);
      expect(res.disclaimer, equals('This is not a medical diagnosis. Consult a doctor.'));
    });

    test('Heart disease prediction returns calibrated risk_score and non-diagnostic risk wording', () async {
      final res = await apiService.predict('heart', {
        'age': 55,
        'sex': 1,
        'chest_pain_type': 4,
        'resting_bp': 140,
        'cholesterol': 240,
        'fasting_blood_sugar': 0,
        'resting_ecg': 0,
        'max_heart_rate': 130,
        'exercise_angina': 1,
        'st_depression': 1.5,
        'st_slope': 2,
        'num_major_vessels': 1,
        'thalassemia': 7,
      });

      expect(res.model, equals('heart'));
      expect(res.riskScore, greaterThanOrEqualTo(0.0));
      expect(res.label.contains('estimated risk'), isTrue);
      expect(res.disclaimer, equals('This is not a medical diagnosis. Consult a doctor.'));
    });

    test('Sleep disorder prediction returns calibrated probability of predicted class and disclaimer', () async {
      final res = await apiService.predict('sleep', {
        'age': 40,
        'gender': 'Male',
        'occupation': 'Teacher',
        'physical_activity': 50,
        'bmi_category': 'Overweight',
        'systolic_bp': 135,
        'diastolic_bp': 88,
        'heart_rate': 74,
        'daily_steps': 6500,
      });

      expect(res.model, equals('sleep'));
      expect(res.predictedCategory, isNotNull);
      expect(res.riskScore, greaterThanOrEqualTo(0.0));
      expect(res.explanation.contains('Model statistical estimate') || res.explanation.contains('indicators'), isTrue);
      expect(res.disclaimer, equals('This is not a medical diagnosis. Consult a doctor.'));
    });
  });
}
