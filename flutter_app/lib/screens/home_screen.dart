import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/health_provider.dart';
import '../localization/app_localizations.dart';
import '../models/prediction_result.dart';
import '../theme/design_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/info_banner.dart';
import '../widgets/section_header.dart';
import '../widgets/status_dot.dart';
import 'form_screen.dart';
import 'result_screen.dart';
import 'history_screen.dart';
import 'performance_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkBackendHealth();
      Provider.of<HealthProvider>(context, listen: false).loadHistory();
    });
  }

  Future<void> _checkBackendHealth() async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final health = Provider.of<HealthProvider>(context, listen: false);
    final ok = await health.apiService.checkHealth();
    settings.setConnectionStatus(ok);
  }

  void _openForm(String modelId) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, _, _) => FormScreen(modelId: modelId),
        transitionDuration: AppMotion.duration(context, AppMotion.normal),
        transitionsBuilder: (_, anim, _, child) {
          return FadeTransition(opacity: anim, child: child);
        },
      ),
    );
  }

  void _showDisclaimerSheet(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final c = AppColors.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shield_outlined, color: c.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    loc.tr('disclaimer'),
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              loc.tr('disclaimer_long'),
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    color: c.onSurfaceMuted,
                  ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final pages = [
      _buildDashboard(context),
      const PerformanceScreen(),
      const HistoryScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        child: pages[_currentIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: loc.tr('home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.analytics_outlined),
            selectedIcon: const Icon(Icons.analytics_rounded),
            label: loc.tr('models_tab'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history_rounded),
            label: loc.tr('history'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: loc.tr('settings'),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final settings = Provider.of<SettingsProvider>(context);
    final health = Provider.of<HealthProvider>(context);
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: () async {
        await _checkBackendHealth();
        await health.loadHistory();
      },
      child: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        children: [
          // Compact Header Bar with StatusDot
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loc.tr('app_title'), style: textTheme.headlineMedium),
                    const SizedBox(height: 2),
                    Text(loc.tr('app_subtitle'), style: textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusDot(
                isOnline: settings.isServerConnected,
                label: settings.isServerConnected
                    ? loc.tr('online')
                    : loc.tr('offline'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // ONE Slim Disclaimer Line with "Learn more" Bottom Sheet
          InfoBanner(
            variant: InfoBannerVariant.warning,
            compact: true,
            title: loc.tr('disclaimer'),
            onTap: () => _showDisclaimerSheet(context),
            trailing: Text(
              loc.tr('learn_more'),
              style: textTheme.labelSmall?.copyWith(
                color: c.riskMedium,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Last Result Summary Card (if one exists)
          if (health.history.isNotEmpty) ...[
            SectionHeader(
              title: loc.tr('recent_checks'),
              actionLabel: loc.tr('view_all'),
              onAction: () => setState(() => _currentIndex = 2),
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildLastCheckCard(context, health.history.first),
            const SizedBox(height: AppSpacing.xl),
          ],

          SectionHeader(title: loc.tr('models')),
          const SizedBox(height: AppSpacing.md),

          _buildModelCard(
            context: context,
            title: loc.tr('diabetes_title'),
            description: loc.tr('diabetes_desc'),
            icon: Icons.bloodtype_outlined,
            accentColor: c.primary,
            modelId: 'diabetes',
            tags: [
              loc.tr('chip_glucose'),
              loc.tr('chip_bmi'),
              loc.tr('chip_insulin'),
              loc.tr('chip_age'),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          _buildModelCard(
            context: context,
            title: loc.tr('heart_title'),
            description: loc.tr('heart_desc'),
            icon: Icons.favorite_outline_rounded,
            accentColor: c.riskHigh,
            modelId: 'heart',
            tags: [
              loc.tr('chip_bp'),
              loc.tr('chip_cp'),
              loc.tr('chip_ca'),
              loc.tr('chip_st'),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          _buildModelCard(
            context: context,
            title: loc.tr('sleep_title'),
            description: loc.tr('sleep_desc'),
            icon: Icons.bedtime_outlined,
            accentColor: c.secondary,
            modelId: 'sleep',
            tags: [
              loc.tr('chip_age'),
              loc.tr('chip_bmi'),
              loc.tr('chip_bp'),
              loc.tr('chip_steps'),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  Widget _buildLastCheckCard(BuildContext context, PredictionResult item) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final lower = item.riskLevel.toLowerCase();
    final (Color fg, Color bg, IconData icon) = switch (lower) {
      'high' => (c.riskHigh, c.riskHighBg, Icons.warning_rounded),
      'medium' => (c.riskMedium, c.riskMediumBg, Icons.info_rounded),
      _ => (c.riskLow, c.riskLowBg, Icons.check_circle_rounded),
    };

    return AppCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ResultScreen(result: item)),
        );
      },
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: fg, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.model.toUpperCase()} • ${item.riskScore.toStringAsFixed(1)}%',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              item.riskLevel,
              style: textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required Color accentColor,
    required String modelId,
    required List<String> tags,
  }) {
    final loc = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      onTap: () => _openForm(modelId),
      semanticLabel: '$title: $description',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs + 2,
            runSpacing: AppSpacing.xs + 2,
            children: tags
                .map(
                  (t) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: c.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(t, style: textTheme.labelSmall),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                loc.tr('start'),
                style: textTheme.labelLarge?.copyWith(color: c.primary),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: c.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
