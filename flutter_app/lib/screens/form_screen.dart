import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';
import '../localization/app_localizations.dart';
import '../models/model_schema.dart';
import 'result_screen.dart';

class FormScreen extends StatefulWidget {
  final String modelId;

  const FormScreen({super.key, required this.modelId});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {};
  ModelSchema? _schema;
  bool _initializedDefaults = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSchema();
    });
  }

  Future<void> _loadSchema() async {
    final provider = Provider.of<HealthProvider>(context, listen: false);
    final schema = await provider.getSchema(widget.modelId);
    if (mounted && schema != null) {
      setState(() {
        _schema = schema;
        if (!_initializedDefaults) {
          for (var field in schema.fields) {
            _formData[field.name] = field.defaultValue;
          }
          _initializedDefaults = true;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final provider = Provider.of<HealthProvider>(context, listen: false);
    final result = await provider.predictRisk(
      modelId: widget.modelId,
      inputs: _formData,
    );

    if (mounted && result != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(result: result),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final provider = Provider.of<HealthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_schema?.title ?? 'Biomarker Assessment'),
      ),
      body: provider.isLoading && _schema == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(localizations.tr('loading_schema')),
                ],
              ),
            )
          : _schema == null
              ? _buildErrorView(context, provider)
              : _buildFormView(context, provider),
    );
  }

  Widget _buildErrorView(BuildContext context, HealthProvider provider) {
    final localizations = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 56, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(
              localizations.tr('server_error'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage ?? 'Unable to connect to ML prediction backend.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadSchema,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry Connection'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormView(BuildContext context, HealthProvider provider) {
    final localizations = AppLocalizations.of(context);

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // Medical Disclaimer Notice
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber.shade300),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.amber.shade900, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    localizations.tr('disclaimer'),
                    style: TextStyle(
                      color: Colors.amber.shade900,
                      fontWeight: FontWeight.bold,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Text(
            _schema!.description,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 14),

          // Pre-filled Demo Values Indicator Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.tune, color: Theme.of(context).colorScheme.onSurfaceVariant, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pre-filled with demo values. Adjust controls to evaluate custom inputs.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Clinical Lab Disclosure for Invasive/Specialized Parameters
          if (widget.modelId == 'heart' || widget.modelId == 'diabetes') ...[
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.science_outlined, color: Colors.blue.shade800, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Educational Demo: Specialized Clinical Parameters',
                          style: TextStyle(
                            color: Colors.blue.shade900,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.modelId == 'diabetes'
                              ? 'Parameters such as 2-Hour Serum Insulin and Skinfold Thickness require specialized clinical venipuncture or caliper tests that most users do not have at home. Representative demo values are pre-filled.'
                              : 'Parameters such as Major Vessels (Fluoroscopy) and Thalassemia Scintigraphy require invasive cardiac catheterization or nuclear imaging that everyday users do not possess. Representative demo values are pre-filled.',
                          style: TextStyle(color: Colors.blue.shade900, fontSize: 11, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),

          // Render Dynamic Schema Fields
          ..._schema!.fields.map((field) => _buildFieldWidget(context, field)),

          const SizedBox(height: 24),

          // Error box if validation failed on API
          if (provider.errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.errorMessage!,
                    style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.bold),
                  ),
                  if (provider.errorDetails != null) ...[
                    const SizedBox(height: 6),
                    ...provider.errorDetails!.map(
                      (d) => Text('• $d', style: TextStyle(color: Colors.red.shade800, fontSize: 12)),
                    ),
                  ]
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Submit Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: provider.isPredicting ? null : _submit,
              child: provider.isPredicting
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        ),
                        SizedBox(width: 12),
                        Text('Analyzing Biomarkers...'),
                      ],
                    )
                  : Text(localizations.tr('submit_assessment')),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildFieldWidget(BuildContext context, SchemaField field) {
    if (field.type == 'choice' && field.choices != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  field.label,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(width: 6),
                Text(
                  '(demo value)',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 10.5, fontStyle: FontStyle.italic),
                ),
              ],
            ),
            if (field.description != null) ...[
              const SizedBox(height: 2),
              Text(field.description!, style: TextStyle(color: Colors.grey.shade600, fontSize: 11.5)),
            ],
            const SizedBox(height: 8),
            DropdownButtonFormField<dynamic>(
              value: _formData[field.name],
              decoration: const InputDecoration(isDense: true),
              items: field.choices!
                  .map(
                    (c) => DropdownMenuItem(
                      value: c.value,
                      child: Text(c.label),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                setState(() {
                  _formData[field.name] = val;
                });
              },
            ),
          ],
        ),
      );
    }

    // Numeric field with Slider and precise display
    final double minVal = field.min ?? 0.0;
    final double maxVal = field.max ?? 100.0;
    final double step = field.step ?? 1.0;
    final double currentVal = (_formData[field.name] as num?)?.toDouble() ?? minVal;

    final int divisions = ((maxVal - minVal) / step).clamp(1, 200).toInt();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.withOpacity(0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          field.label,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '(demo value)',
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 10, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    field.type == 'int'
                        ? '${currentVal.toInt()} ${field.unit ?? ""}'
                        : '${currentVal.toStringAsFixed(1)} ${field.unit ?? ""}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            if (field.description != null) ...[
              const SizedBox(height: 3),
              Text(
                field.description!,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
              ),
            ],
            const SizedBox(height: 6),
            Slider(
              value: currentVal.clamp(minVal, maxVal),
              min: minVal,
              max: maxVal,
              divisions: divisions > 0 ? divisions : null,
              label: field.type == 'int' ? currentVal.toInt().toString() : currentVal.toStringAsFixed(1),
              onChanged: (newVal) {
                setState(() {
                  _formData[field.name] = field.type == 'int' ? newVal.round() : newVal;
                });
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${minVal.toStringAsFixed(0)} ${field.unit ?? ""}', style: TextStyle(color: Colors.grey.shade500, fontSize: 10)),
                Text('${maxVal.toStringAsFixed(0)} ${field.unit ?? ""}', style: TextStyle(color: Colors.grey.shade500, fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
