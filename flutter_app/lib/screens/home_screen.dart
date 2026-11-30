import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../localization/app_localizations.dart';
import '../models/prediction_result.dart';
import '../providers/health_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import '../widgets/ambient_scaffold.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/risk_gauge.dart';
import '../widgets/section_header.dart';
import '../widgets/status_dot.dart';
import '../widgets/v3_icons.dart';
import 'form_screen.dart';
import 'history_screen.dart';
import 'performance_screen.dart';
import 'result_screen.dart';
import 'settings_screen.dart';

/// Root entry widget referenced by `HealthMateApp`.
/// Delegates to [MainShell] which hosts the v3 ambient scaffold, floating
/// bottom navigation bar, and 4-tab [IndexedStack].
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MainShell();
  }
}

/// Top-level v3 navigation shell with [AmbientScaffold], [FloatingNavBar],
/// and an [IndexedStack] preserving tab state across Home, Models, History,
/// and Settings.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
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
    settings.setWakingUp(false);
    final ok = await health.apiService.checkHealth(
      onWaking: () {
        if (mounted) settings.setWakingUp(true);
      },
    );
    if (!mounted) return;
    settings.setWakingUp(false);
    settings.setConnectionStatus(ok);
  }

  Future<void> _refreshAll() async {
    final health = Provider.of<HealthProvider>(context, listen: false);
    await _checkBackendHealth();
    await health.loadHistory();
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

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final mq = MediaQuery.of(context);
    final bottomNavPadding =
        mq.viewPadding.bottom + AppSpacing.navHeight + AppSpacing.navBottom + 24.0;

    return AmbientScaffold(
      body: MediaQuery(
        data: mq.copyWith(
          padding: mq.padding.copyWith(
            bottom: mq.padding.bottom > bottomNavPadding
                ? mq.padding.bottom
                : bottomNavPadding,
          ),
        ),
        child: IndexedStack(
          index: _currentIndex,
          children: [
            _HomeDashboard(
              bottomNavPadding: bottomNavPadding,
              onRefresh: _refreshAll,
              onOpenForm: _openForm,
            ),
            const PerformanceScreen(),
            const HistoryScreen(),
            const SettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: FloatingNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          FloatingNavItem(
            icon: V3IconType.navHome,
            label: loc.tr('home'),
          ),
          FloatingNavItem(
            icon: V3IconType.navModels,
            label: loc.tr('models_tab'),
          ),
          FloatingNavItem(
            icon: V3IconType.navHistory,
            label: loc.tr('history'),
          ),
          FloatingNavItem(
            icon: V3IconType.navSettings,
            label: loc.tr('settings'),
          ),
        ],
      ),
    );
  }
}

class _HomeDashboard extends StatelessWidget {
  final double bottomNavPadding;
  final Future<void> Function() onRefresh;
  final ValueChanged<String> onOpenForm;

  const _HomeDashboard({
    required this.bottomNavPadding,
    required this.onRefresh,
    required this.onOpenForm,
  });

  void _showDisclaimerSheet(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: v3.bgCardSolid,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.r26)),
      ),
      builder: (ctx) {
        final bottomInset = MediaQuery.viewPaddingOf(ctx).bottom;
        return Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xl + bottomInset,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: v3.borderControl,
                    borderRadius: BorderRadius.circular(AppRadius.r999),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  V3Icon.infoCircle(size: 20, color: v3.accentPeach),
                  const SizedBox(width: AppSpacing.sm + 2),
                  Expanded(
                    child: Text(
                      loc.tr('disclaimer'),
                      style: textTheme.titleLarge?.copyWith(
                        color: v3.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                loc.tr('disclaimer_long'),
                style: textTheme.bodyMedium?.copyWith(
                  color: v3.textBodyWarm,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryGradientButton(
                label: loc.tr('done'),
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatRelativeTime(AppLocalizations loc, DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 1) {
      return loc.tr('time_just_now');
    }
    if (diff.inHours < 1) {
      return loc.trParams('time_mins_ago', {'n': '${diff.inMinutes}'});
    }
    if (diff.inDays < 1) {
      return loc.trParams('time_hours_ago', {'n': '${diff.inHours}'});
    }
    return loc.trParams('time_days_ago', {'n': '${diff.inDays}'});
  }

  String _localizedModelTitle(AppLocalizations loc, String model) {
    switch (model.toLowerCase()) {
      case 'diabetes':
        return loc.tr('diabetes_short');
      case 'heart':
        return loc.tr('heart_short');
      case 'sleep':
        return loc.tr('sleep_short');
      default:
        return model;
    }
  }

  String _localizedRiskLevel(AppLocalizations loc, String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'high':
        return loc.tr('risk_high');
      case 'medium':
        return loc.tr('risk_medium');
      default:
        return loc.tr('risk_low');
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final settings = Provider.of<SettingsProvider>(context);
    final health = Provider.of<HealthProvider>(context);
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: onRefresh,
        color: v3.accentLavender,
        backgroundColor: v3.bgCardSolid,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSpacing.screenHorizontal,
            AppSpacing.lg,
            AppSpacing.screenHorizontal,
            bottomNavPadding,
          ),
          children: [
            // Header: neutral static eyebrow + displayHero headline + StatusDot
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.tr('home_eyebrow'),
                        style: textTheme.bodySmall?.copyWith(
                          color: v3.textSecondary,
                          fontWeight: FontWeight.w600,
                          letterSpacing: isRtl ? 0 : 0.25,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs + 2),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: loc.tr('hero_title_prefix'),
                              style: AppTheme.displayHero(
                                isRtl,
                                color: v3.textPrimary,
                              ),
                            ),
                            TextSpan(
                              text: loc.tr('hero_title_accent'),
                              style: AppTheme.displayHero(
                                isRtl,
                                color: v3.accentLavender,
                                italic: !isRtl,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
            const SizedBox(height: AppSpacing.lg + 2),

            // Disclaimer Banner -> Modal Bottom Sheet
            AppGlassCard(
              borderRadius: AppRadius.r16,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md + 2,
                vertical: AppSpacing.md,
              ),
              semanticLabel:
                  '${loc.tr('disclaimer_short')}. ${loc.tr('learn_more')}',
              onTap: () => _showDisclaimerSheet(context),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 24),
                child: Row(
                  children: [
                    V3Icon.infoCircle(size: 18, color: v3.accentPeach),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: Text(
                        loc.tr('disclaimer_short'),
                        style: textTheme.bodySmall?.copyWith(
                          color: v3.textBodyWarm,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      loc.tr('learn_more'),
                      style: textTheme.labelMedium?.copyWith(
                        color: v3.accentLavender,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg + 2),

            // Featured Last Check Card (when history is available)
            if (health.history.isNotEmpty) ...[
              _buildLastCheckCard(
                context: context,
                loc: loc,
                v3: v3,
                latest: health.history.first,
              ),
              const SizedBox(height: AppSpacing.xl),
            ],

            // Section Header: Start a new check · 3 models
            SectionHeader(
              title: loc.tr('start_new_check'),
              trailingText: loc.tr('models_count_3'),
            ),
            const SizedBox(height: AppSpacing.md),

            // 3 Model Cards
            _buildModelCard(
              context: context,
              v3: v3,
              title: loc.tr('diabetes_title'),
              subtitle: loc.tr('diabetes_desc'),
              iconType: V3IconType.droplet,
              accentColor: v3.accentMint,
              iconGradient: v3.gradIconDiabetes,
              modelId: 'diabetes',
            ),
            const SizedBox(height: AppSpacing.md),

            _buildModelCard(
              context: context,
              v3: v3,
              title: loc.tr('heart_title'),
              subtitle: loc.tr('heart_desc'),
              iconType: V3IconType.heart,
              accentColor: v3.accentRose,
              iconGradient: v3.gradIconHeart,
              modelId: 'heart',
            ),
            const SizedBox(height: AppSpacing.md),

            _buildModelCard(
              context: context,
              v3: v3,
              title: loc.tr('sleep_title'),
              subtitle: loc.tr('sleep_desc'),
              iconType: V3IconType.moon,
              accentColor: v3.accentLavender,
              iconGradient: v3.gradIconSleep,
              modelId: 'sleep',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLastCheckCard({
    required BuildContext context,
    required AppLocalizations loc,
    required AppV3Tokens v3,
    required PredictionResult latest,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final lower = latest.riskLevel.toLowerCase();

    final (Color fg, V3IconType badgeIcon) = switch (lower) {
      'high' => (v3.accentRose, V3IconType.infoCircle),
      'medium' => (v3.accentPeach, V3IconType.infoCircle),
      _ => (v3.accentMint, V3IconType.checkmark),
    };

    final modelTitle = _localizedModelTitle(loc, latest.model);
    final relativeTime = _formatRelativeTime(loc, latest.timestamp);
    final riskLabel = _localizedRiskLevel(loc, latest.riskLevel);

    return FeaturedGradientCard(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      semanticLabel:
          '${loc.tr('last_check')}, $relativeTime, $modelTitle, $riskLabel, ${latest.riskScore.round()}%',
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ResultScreen(result: latest)),
        );
      },
      child: Row(
        children: [
          RiskRingMini(
            riskScore: latest.riskScore,
            riskLevel: latest.riskLevel,
            size: 68,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${loc.tr('last_check')} · $relativeTime',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: v3.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  modelTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(
                    color: v3.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.sm + 2,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: fg.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.r999),
                    border: Border.all(
                      color: fg.withValues(alpha: 0.30),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      V3Icon(badgeIcon, size: 12, color: fg),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          riskLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: v3.surfaceControl,
              shape: BoxShape.circle,
              border: Border.all(color: v3.borderControl, width: 1),
            ),
            alignment: Alignment.center,
            child: V3Icon.arrowDirectional(
              size: 16,
              color: v3.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelCard({
    required BuildContext context,
    required AppV3Tokens v3,
    required String title,
    required String subtitle,
    required V3IconType iconType,
    required Color accentColor,
    required LinearGradient iconGradient,
    required String modelId,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return AppGlassCard(
      borderRadius: AppRadius.r22,
      padding: const EdgeInsetsDirectional.all(AppSpacing.md + 2),
      semanticLabel: '$title: $subtitle',
      onTap: () => onOpenForm(modelId),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: iconGradient,
                borderRadius: BorderRadius.circular(AppRadius.r16),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.28),
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: V3Icon(
                iconType,
                size: 24,
                color: accentColor,
              ),
            ),
            const SizedBox(width: AppSpacing.md + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      color: v3.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: v3.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            V3Icon.arrowDirectional(
              size: 20,
              color: v3.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
