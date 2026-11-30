import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../localization/app_localizations.dart';
import '../models/model_schema.dart';
import '../providers/health_provider.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import '../widgets/ambient_scaffold.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/info_banner.dart';
import '../widgets/state_views.dart';
import '../widgets/v3_icons.dart';
import 'result_screen.dart';

class FormScreen extends StatefulWidget {
  final String modelId;

  const FormScreen({super.key, required this.modelId});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _WizardStep {
  final String id;
  final String title;
  final List<SchemaField> fields;

  const _WizardStep({
    required this.id,
    required this.title,
    required this.fields,
  });
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {};
  final Set<String> _editedFields = {};
  final ScrollController _scrollController = ScrollController();

  ModelSchema? _schema;
  bool _initializedDefaults = false;
  bool _showErrorDetails = false;
  int _currentStep = 0;
  String? _validationError;

  static const _labFields = {
    'insulin',
    'skin_thickness',
    'num_major_vessels',
    'thalassemia',
    'cholesterol',
    'fasting_blood_sugar',
    'resting_ecg',
  };

  static const _basicFields = {
    'age',
    'gender',
    'sex',
    'occupation',
    'pregnancies',
  };

  static const _clinicalLabFields = {
    'st_depression',
    'st_slope',
    'exercise_angina',
    'chest_pain_type',
    'diabetes_pedigree',
  };

  static const _featuredNumericFields = {
    'glucose',
    'resting_bp',
    'sleep_duration',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSchema();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadSchema() async {
    final provider = Provider.of<HealthProvider>(context, listen: false);
    provider.clearError();
    final schema = await provider.getSchema(widget.modelId);
    if (mounted && schema != null) {
      setState(() {
        _schema = schema;
        if (!_initializedDefaults) {
          for (final field in schema.fields) {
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
      for (final field in _schema!.fields) {
        _formData[field.name] = field.defaultValue;
      }
      _editedFields.clear();
      _validationError = null;
    });
  }

  bool _isLabField(SchemaField field) => _labFields.contains(field.name);

  String _sectionForField(SchemaField field) {
    if (_basicFields.contains(field.name)) return 'basics';
    if (_isLabField(field) || _clinicalLabFields.contains(field.name)) {
      return 'labs';
    }
    return 'vitals';
  }

  List<_WizardStep> _buildSteps(AppLocalizations loc) {
    if (_schema == null) return const [];
    final fields = _schema!.fields;
    final basics =
        fields.where((f) => _sectionForField(f) == 'basics').toList();
    final vitals =
        fields.where((f) => _sectionForField(f) == 'vitals').toList();
    final labs = fields.where((f) => _sectionForField(f) == 'labs').toList();

    return [
      if (basics.isNotEmpty)
        _WizardStep(
          id: 'basics',
          title: loc.tr('step_basics'),
          fields: basics,
        ),
      if (vitals.isNotEmpty)
        _WizardStep(
          id: 'vitals',
          title: loc.tr('step_vitals'),
          fields: vitals,
        ),
      if (labs.isNotEmpty)
        _WizardStep(
          id: 'labs',
          title: loc.tr('step_labs'),
          fields: labs,
        ),
    ];
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: AppMotion.duration(context, AppMotion.fast),
        curve: Curves.easeOut,
      );
    }
  }

  void _handleBack(int stepCount) {
    if (_currentStep > 0) {
      setState(() {
        _currentStep = (_currentStep - 1).clamp(0, stepCount - 1);
        _validationError = null;
      });
      _scrollToTop();
    } else {
      Navigator.pop(context);
    }
  }

  void _nextStep(List<_WizardStep> steps) {
    if (!(_formKey.currentState?.validate() ?? true)) return;
    _formKey.currentState?.save();

    if (_currentStep < steps.length - 1) {
      setState(() {
        _currentStep++;
        _validationError = null;
      });
      _scrollToTop();
    }
  }

  bool _validateAllSteps(List<_WizardStep> steps) {
    for (int i = 0; i < steps.length; i++) {
      for (final field in steps[i].fields) {
        final val = _formData[field.name];
        if (field.type == 'choice') {
          if (val == null) {
            setState(() {
              _currentStep = i;
              _validationError = '${field.label}: please select an option.';
            });
            _scrollToTop();
            return false;
          }
        } else {
          if (val is! num) {
            setState(() {
              _currentStep = i;
              _validationError = '${field.label}: please enter a valid number.';
            });
            _scrollToTop();
            return false;
          }
          final numVal = val.toDouble();
          if ((field.min != null && numVal < field.min!) ||
              (field.max != null && numVal > field.max!)) {
            final minStr = _formatBound(field, field.min ?? 0);
            final maxStr = _formatBound(field, field.max ?? 100);
            setState(() {
              _currentStep = i;
              _validationError =
                  '${field.label}: must be between $minStr and $maxStr.';
            });
            _scrollToTop();
            return false;
          }
        }
      }
    }
    return true;
  }

  Future<void> _submit(List<_WizardStep> steps) async {
    if (!(_formKey.currentState?.validate() ?? true)) return;
    _formKey.currentState?.save();
    if (!_validateAllSteps(steps)) return;

    setState(() => _validationError = null);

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

  String _formatValue(SchemaField field, double val) {
    if (field.type == 'int') return '${val.round()}';
    final step = field.step ?? 1.0;
    if (step < 0.1) return val.toStringAsFixed(2);
    return val.toStringAsFixed(1);
  }

  String _formatBound(SchemaField field, double val) {
    if (field.type == 'int' || val == val.roundToDouble()) {
      return val.round().toString();
    }
    return val.toStringAsFixed(1);
  }

  String _aboutBody(AppLocalizations loc) {
    return switch (widget.modelId) {
      'diabetes' =>
        'Insulin and Skinfold Thickness require clinical lab/caliper tests. Representative demo values are pre-filled so you can explore the estimate.',
      'heart' =>
        'Fluoroscopy (ca) and Thalassemia scan require specialized hospital imaging. Representative demo values are pre-filled so you can explore the estimate.',
      _ =>
        'This sleep model uses 9 lifestyle and vital-sign features (subjective sleep-quality proxies excluded). Representative demo values are pre-filled.',
    };
  }

  Future<void> _showNumericInputDialog(SchemaField field) async {
    final v3 = AppV3Tokens.of(context);
    final minVal = field.min ?? 0.0;
    final maxVal = field.max ?? 100.0;
    final current = (_formData[field.name] as num?)?.toDouble() ?? minVal;
    final controller = TextEditingController(
      text: _formatValue(field, current),
    );
    String? err;

    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: v3.bgCardSolid,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.r24),
            side: BorderSide(color: v3.borderSubtle),
          ),
          title: Text(
            field.label,
            style: Theme.of(ctx)
                .textTheme
                .titleLarge
                ?.copyWith(color: v3.textPrimary),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: Theme.of(ctx)
                .textTheme
                .bodyLarge
                ?.copyWith(color: v3.textPrimary),
            keyboardType: TextInputType.numberWithOptions(
              decimal: field.type != 'int',
            ),
            decoration: InputDecoration(
              suffixText: field.unit,
              helperText:
                  '${_formatBound(field, minVal)} – ${_formatBound(field, maxVal)} ${field.unit ?? ''}',
              errorText: err,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: v3.textSecondary,
              ),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final parsed = double.tryParse(controller.text.trim());
                if (parsed == null || parsed < minVal || parsed > maxVal) {
                  setDialogState(() {
                    err =
                        'Enter a value between ${_formatBound(field, minVal)} and ${_formatBound(field, maxVal)}';
                  });
                  return;
                }
                Navigator.pop(ctx, parsed);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(72, 48),
              ),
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
        _validationError = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final provider = Provider.of<HealthProvider>(context);
    final v3 = AppV3Tokens.of(context);
    final steps = _buildSteps(loc);
    final activeStep =
        steps.isEmpty ? 0 : _currentStep.clamp(0, steps.length - 1);

    return PopScope(
      canPop: activeStep == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && activeStep > 0) {
          _handleBack(steps.length);
        }
      },
      child: AmbientScaffold(
        showMintOrb: false,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildTopBar(context, loc, v3, steps.length, activeStep),
              Expanded(
                child: provider.isLoading && _schema == null
                    ? ListView(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          AppSpacing.screenHorizontal,
                          AppSpacing.md,
                          AppSpacing.screenHorizontal,
                          AppSpacing.xl,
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
                          const SkeletonLoader(height: 56),
                          const SizedBox(height: AppSpacing.md),
                          const SkeletonLoader(height: 180),
                          const SizedBox(height: AppSpacing.md),
                          const SkeletonLoader(height: 130),
                        ],
                      )
                    : _schema == null
                        ? ErrorState(
                            title: loc.tr('server_error'),
                            message:
                                provider.errorMessage ?? "Can't reach the server.",
                            technicalDetails: provider.technicalErrorDetails,
                            retryLabel: loc.tr('retry'),
                            detailsLabel: loc.tr('details'),
                            onRetry: _loadSchema,
                          )
                        : _buildWizardBody(
                            context,
                            provider,
                            loc,
                            v3,
                            steps,
                            activeStep,
                          ),
              ),
              if (_schema != null && steps.isNotEmpty)
                _buildBottomBar(
                  context,
                  provider,
                  loc,
                  v3,
                  steps,
                  activeStep,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    AppLocalizations loc,
    AppV3Tokens v3,
    int totalSteps,
    int activeStep,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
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
            onPressed: () => _handleBack(totalSteps),
            icon: Transform.flip(
              flipX: true,
              child: V3Icon.arrowDirectional(
                size: 18,
                color: v3.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _shortTitle(loc),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    color: v3.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (totalSteps > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    loc.trParams('step_of', {
                      'current': '${activeStep + 1}',
                      'total': '$totalSteps',
                    }),
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: v3.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildWizardBody(
    BuildContext context,
    HealthProvider provider,
    AppLocalizations loc,
    AppV3Tokens v3,
    List<_WizardStep> steps,
    int activeStep,
  ) {
    if (steps.isEmpty) return const SizedBox.shrink();
    final step = steps[activeStep];
    final featuredIndex = _featuredNumericIndex(step.fields);

    return Form(
      key: _formKey,
      child: ListView(
        controller: _scrollController,
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.screenHorizontal,
          AppSpacing.xs,
          AppSpacing.screenHorizontal,
          AppSpacing.xl,
        ),
        children: [
          _buildStepProgressBar(context, v3, steps, activeStep),
          const SizedBox(height: AppSpacing.md),

          // Collapsible About this form accordion
          CollapsibleAccordionCard(
            title: loc.tr('about_form'),
            leading: V3Icon.infoCircle(size: 18, color: v3.accentPeach),
            borderRadius: AppRadius.r16,
            child: InfoBanner(
              variant: InfoBannerVariant.peach,
              compact: true,
              title: loc.tr('disclaimer'),
              subtitle: _aboutBody(loc),
            ),
          ),

          if (_validationError != null) ...[
            const SizedBox(height: AppSpacing.md),
            InfoBanner(
              variant: InfoBannerVariant.rose,
              compact: true,
              title: _validationError!,
            ),
          ],

          const SizedBox(height: AppSpacing.md),

          // Step fields
          for (int i = 0; i < step.fields.length; i++)
            _buildFieldCard(
              context,
              step.fields[i],
              loc,
              v3,
              isExpandedSlider: i == featuredIndex,
            ),

          if (provider.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.sm),
            InfoBanner(
              variant: InfoBannerVariant.rose,
              title: provider.errorMessage!,
              subtitle: provider.errorDetails?.join('\n'),
              trailing: provider.technicalErrorDetails != null
                  ? TextButton(
                      onPressed: () =>
                          setState(() => _showErrorDetails = !_showErrorDetails),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: v3.accentLavender,
                      ),
                      child: Text(loc.tr('details')),
                    )
                  : null,
            ),
            if (_showErrorDetails && provider.technicalErrorDetails != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
                child: AppGlassCard(
                  borderRadius: AppRadius.r16,
                  padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                  child: Text(
                    provider.technicalErrorDetails!,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: v3.textBodyWarm),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  int _featuredNumericIndex(List<SchemaField> fields) {
    final preferred = fields.indexWhere(
      (f) => f.type != 'choice' && _featuredNumericFields.contains(f.name),
    );
    if (preferred != -1) return preferred;
    return fields.indexWhere((f) => f.type != 'choice');
  }

  Widget _buildStepProgressBar(
    BuildContext context,
    AppV3Tokens v3,
    List<_WizardStep> steps,
    int activeStep,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final animDuration = AppMotion.duration(context, AppMotion.normal);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < steps.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Semantics(
              button: i <= activeStep,
              selected: i == activeStep,
              label: steps[i].title,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: i < activeStep
                    ? () {
                        setState(() {
                          _currentStep = i;
                          _validationError = null;
                        });
                        _scrollToTop();
                      }
                    : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.r999),
                      child: Container(
                        height: 6,
                        width: double.infinity,
                        color: v3.surfaceControl,
                        alignment: AlignmentDirectional.centerStart,
                        child: AnimatedFractionallySizedBox(
                          duration: animDuration,
                          curve: AppMotion.standardCurve,
                          widthFactor: i < activeStep
                              ? 1.0
                              : (i == activeStep ? 0.68 : 0.0),
                          child: Container(
                            height: 6,
                            decoration: BoxDecoration(
                              gradient: v3.gradProgressStep,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.r999),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      steps[i].title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 11.5,
                        fontWeight:
                            i == activeStep ? FontWeight.w700 : FontWeight.w600,
                        color: i == activeStep
                            ? v3.textPrimary
                            : (i < activeStep
                                ? v3.accentLavender
                                : v3.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFieldCard(
    BuildContext context,
    SchemaField field,
    AppLocalizations loc,
    AppV3Tokens v3, {
    required bool isExpandedSlider,
  }) {
    if (field.type == 'choice' && field.choices != null) {
      return _buildChoiceCard(context, field, loc, v3);
    }

    if (isExpandedSlider) {
      return _buildExpandedSliderCard(context, field, loc, v3);
    }
    return _buildCompactStepperCard(context, field, loc, v3);
  }

  Widget _buildChoiceCard(
    BuildContext context,
    SchemaField field,
    AppLocalizations loc,
    AppV3Tokens v3,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final isLab = _isLabField(field);

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      child: AppGlassCard(
        borderRadius: AppRadius.r24,
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    field.label,
                    style: textTheme.titleMedium?.copyWith(
                      color: v3.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (isLab) _labBadge(context, loc, v3),
              ],
            ),
            if (field.description != null && field.description!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                field.description!,
                style: textTheme.bodySmall?.copyWith(color: v3.textSecondary),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<dynamic>(
              key: ValueKey('${field.name}_${_formData[field.name]}'),
              initialValue: _formData[field.name],
              dropdownColor: v3.bgCardSolid,
              icon: V3Icon.chevronDown(size: 18, color: v3.textSecondary),
              style: textTheme.bodyLarge?.copyWith(color: v3.textPrimary),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: v3.surfaceControl,
              ),
              items: field.choices!
                  .map(
                    (ch) => DropdownMenuItem<dynamic>(
                      value: ch.value,
                      child: Text(
                        ch.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                setState(() {
                  _formData[field.name] = val;
                  _editedFields.add(field.name);
                  _validationError = null;
                });
              },
            ),
            if (isLab) _useDemoAction(context, field, loc, v3),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedSliderCard(
    BuildContext context,
    SchemaField field,
    AppLocalizations loc,
    AppV3Tokens v3,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final isLab = _isLabField(field);
    final minVal = field.min ?? 0.0;
    final maxVal = field.max ?? 100.0;
    final step = field.step ?? 1.0;
    final currentVal =
        ((_formData[field.name] as num?)?.toDouble() ?? minVal).clamp(
      minVal,
      maxVal,
    );
    final divisions = ((maxVal - minVal) / step).round().clamp(1, 200);
    final formatted = _formatValue(field, currentVal);

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      child: AppGlassCard(
        borderRadius: AppRadius.r24,
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    field.label,
                    style: textTheme.titleMedium?.copyWith(
                      color: v3.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (isLab) _labBadge(context, loc, v3),
              ],
            ),
            if (field.description != null && field.description!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                field.description!,
                style: textTheme.bodySmall?.copyWith(color: v3.textSecondary),
              ),
            ],
            const SizedBox(height: AppSpacing.md),

            // Stepper - | 42dp Bold Readout | Stepper +
            Row(
              children: [
                StepperButton(
                  semanticLabel: 'Decrease ${field.label}',
                  icon: V3Icon.minus(size: 18, color: v3.textPrimary),
                  onPressed: currentVal <= minVal
                      ? null
                      : () => _stepValue(field, currentVal, -step, minVal, maxVal),
                ),
                Expanded(
                  child: Semantics(
                    button: true,
                    label: '${field.label}: $formatted ${field.unit ?? ''}. ${loc.tr('tap_to_type')}',
                    child: InkWell(
                      onTap: () => _showNumericInputDialog(field),
                      borderRadius: BorderRadius.circular(AppRadius.r16),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    formatted,
                                    style: AppTheme.metricHero(
                                      color: v3.textPrimary,
                                      fontSize: 42,
                                      letterSpacing: -0.02 * 42,
                                    ),
                                  ),
                                  if (field.unit != null &&
                                      field.unit!.isNotEmpty) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      field.unit!,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: v3.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              loc.tr('tap_to_type'),
                              style: textTheme.labelSmall?.copyWith(
                                color: v3.accentLavender,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                StepperButton(
                  semanticLabel: 'Increase ${field.label}',
                  icon: V3Icon.plus(size: 18, color: v3.textPrimary),
                  onPressed: currentVal >= maxVal
                      ? null
                      : () => _stepValue(field, currentVal, step, minVal, maxVal),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.sm),

            // Custom v3 Slider
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 6,
                activeTrackColor: v3.accentViolet,
                inactiveTrackColor: v3.surfaceControl,
                thumbColor: v3.textPrimary,
                overlayColor: v3.accentViolet.withValues(alpha: 0.18),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 13),
                trackShape: const RoundedRectSliderTrackShape(),
              ),
              child: Slider(
                value: currentVal,
                min: minVal,
                max: maxVal,
                divisions: divisions > 0 ? divisions : null,
                onChanged: (val) {
                  setState(() {
                    _formData[field.name] =
                        field.type == 'int' ? val.round() : val;
                    _editedFields.add(field.name);
                    _validationError = null;
                  });
                },
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_formatBound(field, minVal)} ${field.unit ?? ''}'.trim(),
                  style: textTheme.labelSmall?.copyWith(
                    color: v3.textSecondary,
                    fontSize: 11,
                  ),
                ),
                Text(
                  '${_formatBound(field, maxVal)} ${field.unit ?? ''}'.trim(),
                  style: textTheme.labelSmall?.copyWith(
                    color: v3.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),

            if (isLab || _editedFields.contains(field.name))
              _useDemoAction(context, field, loc, v3),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactStepperCard(
    BuildContext context,
    SchemaField field,
    AppLocalizations loc,
    AppV3Tokens v3,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final isLab = _isLabField(field);
    final minVal = field.min ?? 0.0;
    final maxVal = field.max ?? 100.0;
    final step = field.step ?? 1.0;
    final currentVal =
        ((_formData[field.name] as num?)?.toDouble() ?? minVal).clamp(
      minVal,
      maxVal,
    );
    final formatted = _formatValue(field, currentVal);

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      child: AppGlassCard(
        borderRadius: AppRadius.r24,
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    field.label,
                    style: textTheme.titleMedium?.copyWith(
                      color: v3.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (isLab) _labBadge(context, loc, v3),
              ],
            ),
            if (field.description != null && field.description!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                field.description!,
                style: textTheme.bodySmall?.copyWith(color: v3.textSecondary),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                StepperButton(
                  semanticLabel: 'Decrease ${field.label}',
                  icon: V3Icon.minus(size: 18, color: v3.textPrimary),
                  onPressed: currentVal <= minVal
                      ? null
                      : () => _stepValue(field, currentVal, -step, minVal, maxVal),
                ),
                Expanded(
                  child: Semantics(
                    button: true,
                    label: '${field.label}: $formatted ${field.unit ?? ''}. ${loc.tr('tap_to_type')}',
                    child: InkWell(
                      onTap: () => _showNumericInputDialog(field),
                      borderRadius: BorderRadius.circular(AppRadius.r14),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Center(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  formatted,
                                  style: AppTheme.metricTile(
                                    color: v3.textPrimary,
                                    fontSize: 22,
                                  ),
                                ),
                                if (field.unit != null &&
                                    field.unit!.isNotEmpty) ...[
                                  const SizedBox(width: 5),
                                  Text(
                                    field.unit!,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: v3.textSecondary,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                StepperButton(
                  semanticLabel: 'Increase ${field.label}',
                  icon: V3Icon.plus(size: 18, color: v3.textPrimary),
                  onPressed: currentVal >= maxVal
                      ? null
                      : () => _stepValue(field, currentVal, step, minVal, maxVal),
                ),
              ],
            ),
            if (isLab || _editedFields.contains(field.name))
              _useDemoAction(context, field, loc, v3),
          ],
        ),
      ),
    );
  }

  void _stepValue(
    SchemaField field,
    double currentVal,
    double delta,
    double minVal,
    double maxVal,
  ) {
    final next = (currentVal + delta).clamp(minVal, maxVal);
    setState(() {
      _formData[field.name] = field.type == 'int' ? next.round() : next;
      _editedFields.add(field.name);
      _validationError = null;
    });
  }

  Widget _labBadge(
    BuildContext context,
    AppLocalizations loc,
    AppV3Tokens v3,
  ) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: v3.accentPeach.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.r999),
        border: Border.all(color: v3.accentPeach.withValues(alpha: 0.30)),
      ),
      child: Text(
        loc.tr('lab_test'),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: v3.accentPeach,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
      ),
    );
  }

  Widget _useDemoAction(
    BuildContext context,
    SchemaField field,
    AppLocalizations loc,
    AppV3Tokens v3,
  ) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: TextButton(
        onPressed: () {
          setState(() {
            _formData[field.name] = field.defaultValue;
            _editedFields.remove(field.name);
            _validationError = null;
          });
        },
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: v3.accentLavender,
          textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        child: Text(loc.tr('use_demo')),
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    HealthProvider provider,
    AppLocalizations loc,
    AppV3Tokens v3,
    List<_WizardStep> steps,
    int activeStep,
  ) {
    final isFinal = activeStep >= steps.length - 1;

    return Container(
      decoration: BoxDecoration(
        gradient: v3.gradBottomFade,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.screenHorizontal,
            AppSpacing.lg,
            AppSpacing.screenHorizontal,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (provider.isPredicting && provider.isWakingUp) ...[
                InfoBanner(
                  variant: InfoBannerVariant.peach,
                  title: loc.tr('waking_server_title'),
                  subtitle: loc.tr('waking_server_body'),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              PrimaryGradientButton(
                label: isFinal ? loc.tr('get_my_estimate') : loc.tr('next'),
                isLoading: provider.isPredicting,
                loadingLabel: provider.isWakingUp
                    ? loc.tr('waking_server_title')
                    : loc.tr('evaluating'),
                onPressed: provider.isPredicting
                    ? null
                    : () => isFinal ? _submit(steps) : _nextStep(steps),
              ),
              const SizedBox(height: AppSpacing.xs),
              Semantics(
                button: true,
                label: loc.tr('reset_demo_v3'),
                child: TextButton(
                  onPressed: provider.isPredicting ? null : _resetToDemo,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    foregroundColor: v3.textSecondary,
                    textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  child: Text(loc.tr('reset_demo_v3')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
