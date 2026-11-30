import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/health_provider.dart';
import '../localization/app_localizations.dart';
import '../models/prediction_result.dart';
import '../theme/design_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/state_views.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HealthProvider>(context, listen: false).loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final provider = Provider.of<HealthProvider>(context);
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    final filtered = _selectedFilter == 'all'
        ? provider.history
        : provider.history.where((h) => h.model == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.tr('history')),
        actions: [
          if (provider.history.isNotEmpty)
            TextButton.icon(
              onPressed: () => provider.clearHistory(),
              icon: Icon(Icons.delete_sweep_outlined, size: 18, color: c.riskHigh),
              label: Text(
                loc.tr('clear_history'),
                style: TextStyle(color: c.riskHigh),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                _buildFilterChip(context, 'All (${provider.history.length})', 'all'),
                const SizedBox(width: AppSpacing.sm),
                _buildFilterChip(context, loc.tr('diabetes_short'), 'diabetes'),
                const SizedBox(width: AppSpacing.sm),
                _buildFilterChip(context, loc.tr('heart_short'), 'heart'),
                const SizedBox(width: AppSpacing.sm),
                _buildFilterChip(context, loc.tr('sleep_short'), 'sleep'),
              ],
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.history_rounded,
                    title: loc.tr('no_history'),
                    subtitle: loc.tr('no_history_sub'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                    itemBuilder: (ctx, idx) {
                      final item = filtered[idx];
                      return _buildHistoryItem(context, item, provider, loc, c, textTheme);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, String label, String value) {
    final selected = _selectedFilter == value;
    final c = AppColors.of(context);
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _selectedFilter = value),
      selectedColor: c.primary,
      labelStyle: TextStyle(
        color: selected ? c.onPrimary : c.onSurface,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
    );
  }

  Widget _buildHistoryItem(
    BuildContext context,
    PredictionResult item,
    HealthProvider provider,
    AppLocalizations loc,
    AppColors c,
    TextTheme textTheme,
  ) {
    final lower = item.riskLevel.toLowerCase();
    final (Color fg, Color bg, IconData icon) = switch (lower) {
      'high' => (c.riskHigh, c.riskHighBg, Icons.warning_rounded),
      'medium' => (c.riskMedium, c.riskMediumBg, Icons.info_rounded),
      _ => (c.riskLow, c.riskLowBg, Icons.check_circle_rounded),
    };

    final formattedDate = DateFormat.yMMMd().add_jm().format(item.timestamp);

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        decoration: BoxDecoration(
          color: c.riskHigh,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        provider.deleteHistoryItem(item.id);
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.tr('deleted_item')),
            action: SnackBarAction(
              label: loc.tr('undo'),
              onPressed: () => provider.restoreHistoryItem(item),
            ),
          ),
        );
      },
      child: AppCard(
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.model.toUpperCase()} • $formattedDate',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${item.riskScore.toStringAsFixed(1)}%',
                  style: textTheme.titleMedium?.copyWith(color: fg),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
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
          ],
        ),
      ),
    );
  }
}
