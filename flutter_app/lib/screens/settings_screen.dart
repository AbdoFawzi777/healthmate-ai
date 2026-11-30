import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/health_provider.dart';
import '../localization/app_localizations.dart';
import '../theme/design_tokens.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/info_banner.dart';
import '../widgets/section_header.dart';
import '../widgets/segmented_tabs.dart';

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
    final isOk = await health.apiService.checkHealth();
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
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(loc.tr('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // 1. Appearance
          SectionHeader(title: loc.tr('theme_mode')),
          const SizedBox(height: AppSpacing.sm),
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
          const SizedBox(height: AppSpacing.xl),

          // 2. Language
          SectionHeader(title: loc.tr('language')),
          const SizedBox(height: AppSpacing.sm),
          SegmentedTabs<String>(
            selected: settings.locale.languageCode,
            onChanged: (code) => settings.setLocale(Locale(code)),
            items: [
              SegmentedTabItem(value: 'en', label: loc.tr('english')),
              SegmentedTabItem(value: 'ar', label: loc.tr('arabic')),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // 3. Connection
          SectionHeader(title: loc.tr('server_status')),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    labelText: loc.tr('server_url'),
                    hintText: 'http://127.0.0.1:5000',
                    prefixIcon: const Icon(Icons.link_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    ActionChip(
                      label: const Text('Emulator (10.0.2.2)'),
                      onPressed: () {
                        _urlController.text = 'http://10.0.2.2:5000';
                      },
                    ),
                    ActionChip(
                      label: const Text('USB / Local (127.0.0.1)'),
                      onPressed: () {
                        _urlController.text = 'http://127.0.0.1:5000';
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: loc.tr('test_connection'),
                  icon: Icons.network_check_rounded,
                  isLoading: settings.isCheckingConnection,
                  onPressed: _testConnection,
                ),
                if (_connectionFeedback != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  InfoBanner(
                    variant: (_connectionSuccess ?? false)
                        ? InfoBannerVariant.success
                        : InfoBannerVariant.danger,
                    compact: true,
                    title: _connectionFeedback!,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // 4. About & Disclaimer
          SectionHeader(title: loc.tr('about_section')),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HealthMate AI v2.0 (ui-v2)',
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Educational ML risk estimation project powered by scikit-learn pipelines, Flask REST API, and Flutter.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                InfoBanner(
                  variant: InfoBannerVariant.warning,
                  compact: true,
                  title: loc.tr('disclaimer'),
                  subtitle: loc.tr('disclaimer_long'),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Fonts: Inter & IBM Plex Sans Arabic (OFL).',
                  style: textTheme.labelSmall?.copyWith(color: c.onSurfaceMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
