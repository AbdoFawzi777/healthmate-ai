import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../localization/app_localizations.dart';
import '../providers/health_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import '../widgets/ambient_scaffold.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/info_banner.dart';
import '../widgets/section_header.dart';
import '../widgets/segmented_tabs.dart';
import '../widgets/status_dot.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _urlController;
  String? _connectionFeedback;
  bool? _connectionSuccess;

  @override
  void initState() {
    super.initState();
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    _urlController = TextEditingController(text: settings.baseUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final health = Provider.of<HealthProvider>(context, listen: false);
    final loc = AppLocalizations.of(context);

    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    await settings.setBaseUrl(url);
    health.updateApiBaseUrl(url);

    settings.setIsCheckingConnection(true);
    final isOk = await health.apiService.checkHealth(
      onWaking: () {
        if (mounted) settings.setWakingUp(true);
      },
    );
    settings.setIsCheckingConnection(false);
    settings.setConnectionStatus(isOk);

    if (mounted) {
      setState(() {
        _connectionSuccess = isOk;
        _connectionFeedback = isOk
            ? '${loc.tr('connected')} ($url)'
            : loc.tr('disconnected');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final settings = Provider.of<SettingsProvider>(context);
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final bottomPadding = 118.0 + bottomInset;

    return AmbientScaffold(
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.screenHorizontal,
          topInset + AppSpacing.topHome,
          AppSpacing.screenHorizontal,
          bottomPadding,
        ),
        children: [
          Text(
            loc.tr('settings'),
            style: AppTheme.displayHero(isRtl, color: v3.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xl),

          // 1. Appearance
          AppGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(title: loc.tr('theme_mode')),
                const SizedBox(height: AppSpacing.md),
                SegmentedTabs<ThemeMode>(
                  selected: settings.themeMode,
                  onChanged: (mode) => settings.setThemeMode(mode),
                  items: [
                    SegmentedTabItem(
                      value: ThemeMode.system,
                      label: loc.tr('system'),
                      icon: Icons.brightness_auto_outlined,
                    ),
                    SegmentedTabItem(
                      value: ThemeMode.light,
                      label: loc.tr('light'),
                      icon: Icons.light_mode_outlined,
                    ),
                    SegmentedTabItem(
                      value: ThemeMode.dark,
                      label: loc.tr('dark'),
                      icon: Icons.dark_mode_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 2. Language
          AppGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(title: loc.tr('language')),
                const SizedBox(height: AppSpacing.md),
                SegmentedTabs<String>(
                  selected: settings.locale.languageCode,
                  onChanged: (code) => settings.setLocale(Locale(code)),
                  items: [
                    SegmentedTabItem(value: 'en', label: loc.tr('english')),
                    SegmentedTabItem(value: 'ar', label: loc.tr('arabic')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 3. Server Connection
          AppGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        loc.tr('server_status'),
                        style: textTheme.titleLarge?.copyWith(
                          color: v3.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusDot(
                      isOnline: settings.isServerConnected,
                      isWaking: settings.isWakingUp,
                      label: settings.isWakingUp
                          ? loc.tr('status_waking')
                          : (settings.isServerConnected
                              ? loc.tr('connected')
                              : loc.tr('offline')),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  style: textTheme.bodyLarge?.copyWith(color: v3.textPrimary),
                  decoration: InputDecoration(
                    labelText: loc.tr('server_url'),
                    labelStyle: textTheme.bodySmall?.copyWith(
                      color: v3.textSecondary,
                    ),
                    hintText: 'http://127.0.0.1:5000',
                    hintStyle: textTheme.bodyMedium?.copyWith(
                      color: v3.textSecondary,
                    ),
                    prefixIcon: Icon(
                      Icons.link_rounded,
                      color: v3.accentLavender,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _QuickFillChip(
                      label: '10.0.2.2:5000',
                      onTap: () {
                        _urlController.text = 'http://10.0.2.2:5000';
                      },
                    ),
                    _QuickFillChip(
                      label: '127.0.0.1:5000',
                      onTap: () {
                        _urlController.text = 'http://127.0.0.1:5000';
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryGradientButton(
                  label: loc.tr('test_connection'),
                  icon: Icons.network_check_rounded,
                  isLoading: settings.isCheckingConnection,
                  loadingLabel: settings.isWakingUp
                      ? loc.tr('waking_server_title')
                      : null,
                  onPressed: _testConnection,
                ),
                if (settings.isCheckingConnection && settings.isWakingUp) ...[
                  const SizedBox(height: AppSpacing.md),
                  InfoBanner(
                    variant: InfoBannerVariant.peach,
                    title: loc.tr('waking_server_title'),
                    subtitle: loc.tr('waking_server_body'),
                  ),
                ] else if (_connectionFeedback != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  InfoBanner(
                    variant: (_connectionSuccess ?? false)
                        ? InfoBannerVariant.mint
                        : InfoBannerVariant.rose,
                    compact: true,
                    title: _connectionFeedback!,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 4. About & Disclaimer
          AppGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(title: loc.tr('about_section')),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'HealthMate AI v3.0',
                  style: textTheme.titleMedium?.copyWith(
                    color: v3.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Educational ML risk estimation project powered by scikit-learn pipelines, Flask REST API, and Flutter.',
                  style: textTheme.bodySmall?.copyWith(
                    color: v3.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                InfoBanner(
                  variant: InfoBannerVariant.peach,
                  compact: true,
                  title: loc.tr('disclaimer'),
                  subtitle: loc.tr('disclaimer_long'),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Fonts: Fraunces, Manrope & IBM Plex Sans Arabic (OFL).',
                  style: textTheme.labelSmall?.copyWith(
                    color: v3.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickFillChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickFillChip({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: label,
      child: ActionChip(
        materialTapTargetSize: MaterialTapTargetSize.padded,
        backgroundColor: v3.surfaceControl,
        side: BorderSide(color: v3.borderControl, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.r999),
        ),
        label: Text(
          label,
          style: textTheme.labelMedium?.copyWith(
            color: v3.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        onPressed: onTap,
      ),
    );
  }
}
