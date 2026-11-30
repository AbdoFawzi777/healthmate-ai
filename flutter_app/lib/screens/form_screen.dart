import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';
import '../localization/app_localizations.dart';
import '../models/model_schema.dart';
import '../theme/design_tokens.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/info_banner.dart';
import '../widgets/section_header.dart';
import '../widgets/state_views.dart';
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
  final Set<String> _editedFields = {};
  ModelSchema? _schema;
  bool _initializedDefaults = false;
  bool _showErrorDetails = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSchema();
    });
  }

  Future<void> _loadSchema() async {
    final provider = Provider.of<HealthProvider>(context, listen: false);
    provider.clearError();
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

  void _resetToDemo() {
    if (_schema == null) return;
    setState(() {
      for (var field in _schema!.fields) {
        _formData[field.name] = field.defaultValue;
      }
      _editedFields.clear();
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? true)) return;
    _formKey.currentState?.save();

    final provider = Provider.of<HealthProvider>(context, listen: false);
    final result = await provider.predictRisk(
      modelId: widget.modelId,
      inputs: _formData,
    );

    if (mounted && result != null) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, _, _) => ResultScreen(result: result),
          transitionDuration: AppMotion.duration(context, AppMotion.normal),
          transitionsBuilder: (_, anim, _, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      );
    }
  }

  String _shortTitle(AppLocalizations loc) {
    return switch (widget.modelId) {
      'diabetes' => loc.tr('diabetes_short'),
      'heart' => loc.tr('heart_short'),
      _ => loc.tr('sleep_short'),
    };
  }

  bool _isLabField(SchemaField field) {
    return const {
      'insulin',
      'skin_thickness',
      'num_major_vessels',
      'thalassemia',
      'cholesterol',
      'fasting_blood_sugar',
      'resting_ecg',
    }.contains(field.name);
  }

  String _sectionForField(SchemaField field) {
    if (const {'age', 'gender', 'sex', 'occupation', 'pregnancies'}.contains(field.name)) {
      return 'basics';
    }
    if (_isLabField(field) || const {'st_depression', 'st_slope', 'exercise_angina', 'chest_pain_type', 'diabetes_pedigree'}.contains(field.name)) {
      return 'labs';
    }
    return 'vitals';
  }

  Future<void> _showNumericInputDialog(SchemaField field) async {
    final minVal = field.min ?? 0.0;
    final maxVal = field.max ?? 100.0;
    final current = (_formData[field.name] as num?)?.toDouble() ?? minVal;
    final controller = TextEditingController(
      text: field.type == 'int' ? '${current.toInt()}' : current.toStringAsFixed(1),
    );
    String? err;

    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(field.label),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.numberWithOptions(
              decimal: field.type != 'int',
            ),
            decoration: InputDecoration(
              suffixText: field.unit,
              helperText: '${minVal.toStringAsFixed(0)} – ${maxVal.toStringAsFixed(0)} ${field.unit ?? ''}',
              errorText: err,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final parsed = double.tryParse(controller.text.trim());
                if (parsed == null || parsed < minVal || parsed > maxVal) {
                  setDialogState(() {
                    err = 'Enter a value between ${minVal.toStringAsFixed(0)} and ${maxVal.toStringAsFixed(0)}';
                  });
                  return;
                }
                Navigator.pop(ctx, parsed);
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _formData[field.name] = field.type == 'int' ? result.round() : result;
        _editedFields.add(field.name);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final provider = Provider.of<HealthProvider>(context);
    final c = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_shortTitle(loc)),
        actions: [
          if (_schema != null)
            TextButton(
              onPressed: _resetToDemo,
              child: Text(loc.tr('reset_demo')),
            ),
        ],
      ),
      body: provider.isLoading && _schema == null
          ? ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: const [
                SkeletonLoader(height: 64),
                SizedBox(height: AppSpacing.md),
                SkeletonLoader(height: 140),
                SizedBox(height: AppSpacing.md),
                SkeletonLoader(height: 140),
              ],
            )
          : _schema == null
              ? ErrorState(
                  title: loc.tr('server_error'),
                  message: provider.errorMessage ?? "Can't reach the server.",
                  technicalDetails: provider.technicalErrorDetails,
                  retryLabel: loc.tr('retry'),
                  detailsLabel: loc.tr('details'),
                  onRetry: _loadSchema,
                )
              : _buildFormBody(context, provider, loc, c),
      bottomNavigationBar: _schema == null
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border(top: BorderSide(color: c.outline.withValues(alpha: 0.6))),
                ),
                child: PrimaryButton(
                  label: loc.tr('submit_assessment'),
                  icon: Icons.analytics_outlined,
                  isLoading: provider.isPredicting,
                  loadingLabel: loc.tr('evaluating'),
                  onPressed: _submit,
                ),
              ),
            ),
    );
  }

  Widget _buildFormBody(
    BuildContext context,
    HealthProvider provider,
    AppLocalizations loc,
    AppColors c,
  ) {
    final fields = _schema!.fields;
    final basics = fields.where((f) => _sectionForField(f) == 'basics').toList();
    final vitals = fields.where((f) => _sectionForField(f) == 'vitals').toList();
    final labs = fields.where((f) => _sectionForField(f) == 'labs').toList();

    final progress = fields.isEmpty
        ? 1.0
        : (_editedFields.length / fields.length).clamp(0.08, 1.0);

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Progress indicator
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: c.surfaceVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(c.primary),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                '${fields.length} fields',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // ONE Collapsible "About this form" card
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
                leading: Icon(Icons.info_outline_rounded, color: c.info),
                title: Text(
                  loc.tr('about_form'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(
                  loc.tr('disclaimer'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                children: [
                  InfoBanner(
                    variant: InfoBannerVariant.info,
                    compact: true,
                    title: 'Demo values are pre-filled',
                    subtitle: widget.modelId == 'diabetes'
                        ? 'Insulin and Skinfold Thickness require clinical lab/caliper tests. Representative demo values are pre-filled.'
                        : widget.modelId == 'heart'
                            ? 'Fluoroscopy (ca) and Thalassemia scan require specialized hospital imaging. Representative demo values are pre-filled.'
                            : 'This sleep model uses 9 lifestyle and vital-sign features (subjective sleep-quality proxies excluded).',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          if (basics.isNotEmpty) ...[
            SectionHeader(title: loc.tr('section_basics')),
            const SizedBox(height: AppSpacing.sm),
            ...basics.map((f) => _buildField(context, f, loc, c)),
            const SizedBox(height: AppSpacing.md),
          ],

          if (vitals.isNotEmpty) ...[
            SectionHeader(title: loc.tr('section_vitals')),
            const SizedBox(height: AppSpacing.sm),
            ...vitals.map((f) => _buildField(context, f, loc, c)),
            const SizedBox(height: AppSpacing.md),
          ],

          if (labs.isNotEmpty) ...[
            SectionHeader(title: loc.tr('section_labs')),
            const SizedBox(height: AppSpacing.sm),
            ...labs.map((f) => _buildField(context, f, loc, c)),
          ],

          if (provider.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.md),
            InfoBanner(
              variant: InfoBannerVariant.danger,
              title: provider.errorMessage!,
              subtitle: provider.errorDetails?.join('\n'),
              trailing: provider.technicalErrorDetails != null
                  ? TextButton(
                      onPressed: () =>
                          setState(() => _showErrorDetails = !_showErrorDetails),
                      child: Text(loc.tr('details')),
                    )
                  : null,
            ),
            if (_showErrorDetails && provider.technicalErrorDetails != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  provider.technicalErrorDetails!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  Widget _buildField(
    BuildContext context,
    SchemaField field,
    AppLocalizations loc,
    AppColors c,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final isLab = _isLabField(field);

    if (field.type == 'choice' && field.choices != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(field.label, style: textTheme.titleMedium)),
                  if (isLab) _labBadge(context, loc, c),
                ],
              ),
              if (field.description != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(field.description!, style: textTheme.bodySmall),
              ],
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<dynamic>(
                initialValue: _formData[field.name],
                decoration: const InputDecoration(isDense: true),
                items: field.choices!
                    .map((ch) => DropdownMenuItem(value: ch.value, child: Text(ch.label)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _formData[field.name] = val;
                    _editedFields.add(field.name);
                  });
                },
              ),
              if (isLab) _useDemoAction(context, field, loc, c),
            ],
          ),
        ),
      );
    }

    final minVal = field.min ?? 0.0;
    final maxVal = field.max ?? 100.0;
    final step = field.step ?? 1.0;
    final currentVal = (_formData[field.name] as num?)?.toDouble() ?? minVal;
    final divisions = ((maxVal - minVal) / step).clamp(1, 200).toInt();
    final formattedVal = field.type == 'int'
        ? '${currentVal.toInt()} ${field.unit ?? ''}'.trim()
        : '${currentVal.toStringAsFixed(1)} ${field.unit ?? ''}'.trim();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(field.label, style: textTheme.titleMedium),
                ),
                if (isLab) ...[
                  _labBadge(context, loc, c),
                  const SizedBox(width: AppSpacing.sm),
                ],
                InkWell(
                  onTap: () => _showNumericInputDialog(field),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 36),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs + 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: c.primary.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formattedVal,
                          style: textTheme.labelLarge?.copyWith(color: c.primary),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.edit_outlined, size: 14, color: c.primary),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (field.description != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(field.description!, style: textTheme.bodySmall),
            ],
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                IconButton(
                  tooltip: 'Decrease ${field.label}',
                  onPressed: currentVal <= minVal
                      ? null
                      : () {
                          final next = (currentVal - step).clamp(minVal, maxVal);
                          setState(() {
                            _formData[field.name] =
                                field.type == 'int' ? next.round() : next;
                            _editedFields.add(field.name);
                          });
                        },
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                ),
                Expanded(
                  child: Slider(
                    value: currentVal.clamp(minVal, maxVal),
                    min: minVal,
                    max: maxVal,
                    divisions: divisions > 0 ? divisions : null,
                    onChanged: (val) {
                      setState(() {
                        _formData[field.name] =
                            field.type == 'int' ? val.round() : val;
                        _editedFields.add(field.name);
                      });
                    },
                  ),
                ),
                IconButton(
                  tooltip: 'Increase ${field.label}',
                  onPressed: currentVal >= maxVal
                      ? null
                      : () {
                          final next = (currentVal + step).clamp(minVal, maxVal);
                          setState(() {
                            _formData[field.name] =
                                field.type == 'int' ? next.round() : next;
                            _editedFields.add(field.name);
                          });
                        },
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${minVal.toStringAsFixed(0)} ${field.unit ?? ''}', style: textTheme.labelSmall),
                Text('${maxVal.toStringAsFixed(0)} ${field.unit ?? ''}', style: textTheme.labelSmall),
              ],
            ),
            if (isLab) _useDemoAction(context, field, loc, c),
          ],
        ),
      ),
    );
  }

  Widget _labBadge(BuildContext context, AppLocalizations loc, AppColors c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: c.infoBg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        loc.tr('lab_test'),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: c.info,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }

  Widget _useDemoAction(
    BuildContext context,
    SchemaField field,
    AppLocalizations loc,
    AppColors c,
  ) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: TextButton(
        onPressed: () {
          setState(() {
            _formData[field.name] = field.defaultValue;
            _editedFields.remove(field.name);
          });
        },
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 40),
          foregroundColor: c.primary,
        ),
        child: Text(loc.tr('use_demo')),
      ),
    );
  }
}
