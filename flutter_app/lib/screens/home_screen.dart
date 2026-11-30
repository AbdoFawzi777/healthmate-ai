import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';
import '../providers/settings_provider.dart';
import '../localization/app_localizations.dart';
import '../theme/app_theme.dart';
import 'form_screen.dart';
import 'result_screen.dart';
import 'performance_screen.dart';
import 'history_screen.dart';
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
    });
  }

  Future<void> _checkBackendHealth() async {
    final healthProvider = Provider.of<HealthProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    final isHealthy = await healthProvider.checkServerHealth();
    settingsProvider.setConnectionStatus(isHealthy);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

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
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: localizations.tr('home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.analytics_outlined),
            selectedIcon: const Icon(Icons.analytics),
            label: localizations.tr('performance'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: localizations.tr('history'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: localizations.tr('settings'),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final settings = Provider.of<SettingsProvider>(context);
    final health = Provider.of<HealthProvider>(context);

    return RefreshIndicator(
      onRefresh: () async {
        await _checkBackendHealth();
        await health.loadHistory();
      },
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // Header Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations.tr('app_title'),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      localizations.tr('app_subtitle'),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Server Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: settings.isServerConnected
                      ? Colors.green.withOpacity(0.12)
                      : Colors.red.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: settings.isServerConnected
                      ? Border.all(color: Colors.green.shade400, width: 1)
                      : Border.all(color: Colors.red.shade400, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 4,
                      backgroundColor: settings.isServerConnected
                          ? Colors.green.shade600
                          : Colors.red.shade600,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      settings.isServerConnected
                          ? localizations.tr('online')
                          : localizations.tr('offline'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: settings.isServerConnected
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // MANDATORY MEDICAL DISCLAIMER BANNER
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.amber.shade300, width: 1.5),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.amber.shade900, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.tr('disclaimer'),
                        style: TextStyle(
                          color: Colors.amber.shade900,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        localizations.tr('disclaimer_long'),
                        style: TextStyle(
                          color: Colors.amber.shade800,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          Text(
            localizations.tr('models'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),

          // 1. Diabetes Card
          _buildModelCard(
            context: context,
            title: localizations.tr('diabetes_title'),
            description: localizations.tr('diabetes_desc'),
            icon: Icons.bloodtype_outlined,
            gradientColors: [const Color(0xFF0F6E72), const Color(0xFF1E9096)],
            modelId: 'diabetes',
            chips: ['Glucose', 'BMI', 'Insulin', 'Age'],
          ),
          const SizedBox(height: 14),

          // 2. Heart Disease Card
          _buildModelCard(
            context: context,
            title: localizations.tr('heart_title'),
            description: localizations.tr('heart_desc'),
            icon: Icons.favorite_border_rounded,
            gradientColors: [const Color(0xFFD64045), const Color(0xFFE96A6E)],
            modelId: 'heart',
            chips: ['Resting BP', 'Chest Pain', 'Fluoroscopy', 'ST Depression'],
          ),
          const SizedBox(height: 14),

          // 3. Sleep Health Card
          _buildModelCard(
            context: context,
            title: localizations.tr('sleep_title'),
            description: localizations.tr('sleep_desc'),
            icon: Icons.bedtime_outlined,
            gradientColors: [const Color(0xFF3D5A80), const Color(0xFF567EA6)],
            modelId: 'sleep',
            chips: ['Age', 'BMI', 'Blood Pressure', 'Daily Steps'],
          ),
          const SizedBox(height: 24),

          // Recent Checks Section
          if (health.history.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localizations.tr('recent_checks'),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _currentIndex = 2; // Jump to history tab
                    });
                  },
                  child: Text(localizations.tr('view_all')),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...health.history.take(3).map((item) => _buildRecentItemTile(context, item)),
          ],
        ],
      ),
    );
  }

  Widget _buildModelCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required List<Color> gradientColors,
    required String modelId,
    required List<String> chips,
  }) {
    final localizations = AppLocalizations.of(context);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FormScreen(modelId: modelId),
          ),
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: gradientColors[0].withOpacity(0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.88),
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: chips
                  .map(
                    (chip) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        chip,
                        style: const TextStyle(color: Colors.white, fontSize: 10.5),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                localizations.tr('check_now') + ' →',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentItemTile(BuildContext context, dynamic item) {
    Color badgeColor = AppTheme.getRiskColor(item.riskLevel);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ResultScreen(result: item),
            ),
          );
        },
        leading: CircleAvatar(
          backgroundColor: badgeColor.withOpacity(0.15),
          child: Icon(
            item.model == 'diabetes'
                ? Icons.bloodtype
                : item.model == 'heart'
                    ? Icons.favorite
                    : Icons.bedtime,
            color: badgeColor,
            size: 20,
          ),
        ),
        title: Text(
          item.label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: Text(
          '${item.model.toUpperCase()} • ${item.riskScore.toStringAsFixed(1)}% risk score',
          style: const TextStyle(fontSize: 11.5),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: badgeColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            item.riskLevel,
            style: TextStyle(
              color: badgeColor,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }
}
