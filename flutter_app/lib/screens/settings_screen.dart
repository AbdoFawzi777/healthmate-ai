import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/health_provider.dart';
import '../localization/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _urlController;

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

    settings.setIsCheckingConnection(true);
    await settings.setBaseUrl(_urlController.text);
    health.updateApiBaseUrl(_urlController.text);

    final isOk = await health.checkServerHealth();
    settings.setConnectionStatus(isOk);
    settings.setIsCheckingConnection(false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isOk
                ? 'Connected to HealthMate API successfully!'
                : 'Could not connect to ${_urlController.text}. Ensure backend is running.',
          ),
          backgroundColor: isOk ? Colors.green.shade700 : Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.tr('settings')),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // Section 1: Backend Connection
          Text(
            localizations.tr('server_status'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withOpacity(0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 6,
                      backgroundColor: settings.isServerConnected ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      settings.isServerConnected
                          ? localizations.tr('connected')
                          : localizations.tr('disconnected'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: settings.isServerConnected ? Colors.green.shade700 : Colors.red.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _urlController,
                  decoration: InputDecoration(
                    labelText: localizations.tr('server_url'),
                    hintText: 'http://10.0.2.2:5000',
                    prefixIcon: const Icon(Icons.link),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('Android (10.0.2.2)', style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        _urlController.text = 'http://10.0.2.2:5000';
                      },
                    ),
                    ActionChip(
                      label: const Text('Local (127.0.0.1)', style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        _urlController.text = 'http://127.0.0.1:5000';
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: settings.isCheckingConnection ? null : _testConnection,
                    icon: settings.isCheckingConnection
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.network_check),
                    label: Text(localizations.tr('test_connection')),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section 2: Appearance & Theme
          Text(
            localizations.tr('theme_mode'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withOpacity(0.15)),
            ),
            child: Column(
              children: [
                RadioListTile<ThemeMode>(
                  title: Text(localizations.tr('system')),
                  value: ThemeMode.system,
                  groupValue: settings.themeMode,
                  onChanged: (val) {
                    if (val != null) settings.setThemeMode(val);
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: Text(localizations.tr('light')),
                  value: ThemeMode.light,
                  groupValue: settings.themeMode,
                  onChanged: (val) {
                    if (val != null) settings.setThemeMode(val);
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: Text(localizations.tr('dark')),
                  value: ThemeMode.dark,
                  groupValue: settings.themeMode,
                  onChanged: (val) {
                    if (val != null) settings.setThemeMode(val);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section 3: Language
          Text(
            localizations.tr('language'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withOpacity(0.15)),
            ),
            child: Column(
              children: [
                RadioListTile<String>(
                  title: const Text('English (en)'),
                  value: 'en',
                  groupValue: settings.locale.languageCode,
                  onChanged: (val) {
                    if (val != null) settings.setLocale(Locale(val));
                  },
                ),
                RadioListTile<String>(
                  title: const Text('العربية (Arabic - ar)'),
                  value: 'ar',
                  groupValue: settings.locale.languageCode,
                  onChanged: (val) {
                    if (val != null) settings.setLocale(Locale(val));
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section 4: About & Disclaimer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withOpacity(0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.health_and_safety, color: Color(0xFF0F6E72)),
                    SizedBox(width: 8),
                    Text(
                      'HealthMate AI v1.0.0',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Educational & Portfolio Project.\nThree trained machine learning models with full scikit-learn pipelines, Flask REST API, and cross-platform Flutter client.',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const Divider(height: 24),
                Text(
                  localizations.tr('disclaimer'),
                  style: TextStyle(
                    color: Colors.amber.shade900,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
