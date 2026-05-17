import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import 'package:my_store/shared/extensions/num_extensions.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../data/dashboard_repository.dart';
import '../../activities/presentation/activity_screen.dart';
import '../../reports/pdf_report_service.dart';
import '../../reports/presentation/reports_screen.dart';
import '../../inventory/presentation/item_form_screen.dart';
import '../../customers/presentation/customers_screen.dart';
import 'package:my_store/mini_apps/my_store/core/screens/app_shell.dart';

/// Main dashboard with asset breakdown, alerts, and quick actions
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);
    final c = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Store'),
        leading: IconButton(
          icon: const Icon(Icons.apps_rounded),
          tooltip: 'Back to Launcher',
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Activity Log',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ActivityScreen()),
            ),
          ),
        ],
      ),
      body: stats.when(
        data: (data) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(dashboardStatsProvider),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ─── Hero Total Wealth ───
              _buildHeroWealth(context, data),
              const SizedBox(height: 24),

              // ─── Sales Trends Chart ───
              Text('Sales Trends (Last 7 Days)', style: context.textStyles.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              _buildSalesChart(context, data.weeklySales),
              const SizedBox(height: 24),

              // ─── Asset Breakdown ───
              Text('Financial Overview', style: context.textStyles.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              _buildAssetGrid(context, data),
              const SizedBox(height: 24),

              // ─── Quick Actions ───
              Text('Quick Actions', style: context.textStyles.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _QuickAction(
                    icon: Icons.add_shopping_cart, 
                    label: 'New Sale', 
                    color: c.primary, 
                    onTap: () => ref.read(currentTabProvider.notifier).state = 1,
                  ),
                  _QuickAction(
                    icon: Icons.add_box_outlined, 
                    label: 'Add Item', 
                    color: c.tertiary, 
                    onTap: () {
                      ref.read(currentTabProvider.notifier).state = 2;
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => ItemFormScreen(),
                      );
                    },
                  ),
                  _QuickAction(
                    icon: Icons.person_add, 
                    label: 'New Customer', 
                    color: c.secondary, 
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomersScreen())),
                  ),
                  _QuickAction(icon: Icons.assessment, label: 'Reports', color: Colors.indigo, onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen()));
                  }),
                ],
              ),
              const SizedBox(height: 24),

              // ─── Low Stock Alert ───
              _AlertSection(
                title: 'Low Stock Items',
                icon: Icons.warning_amber_rounded,
                iconColor: Colors.amber.shade700,
                items: data.lowStockItems,
                emptyMessage: 'All items are well-stocked! 🎉',
                onTap: () => ref.read(pdfReportServiceProvider).generateLowStockReport(),
              ),
              const SizedBox(height: 16),

              // ─── Expiring Soon Alert ───
              _AlertSection(
                title: 'Expiring Soon',
                icon: Icons.schedule,
                iconColor: Colors.red.shade600,
                items: data.expiringItems,
                emptyMessage: 'No items expiring soon! ✅',
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading dashboard: $e')),
      ),
    );
  }

  Widget _buildSalesChart(BuildContext context, List<double> weeklySales) {
    final c = Theme.of(context).colorScheme;
    
    return Container(
      height: 200,
      padding: const EdgeInsets.fromLTRB(16, 24, 24, 12),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, meta) {
                  final day = DateTime.now().subtract(Duration(days: 6 - val.toInt()));
                  return Text(DateFormat('E').format(day)[0], style: TextStyle(fontSize: 10, color: c.outline));
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: weeklySales.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
              isCurved: true,
              color: c.primary,
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [c.primary.withValues(alpha: 0.3), c.primary.withValues(alpha: 0)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroWealth(BuildContext context, DashboardStats data) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c.primary, c.primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: c.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Store Wealth', style: TextStyle(color: c.onPrimary.withValues(alpha: 0.8), fontSize: 14, fontWeight: FontWeight.w600)),
              Icon(Icons.account_balance_wallet, color: c.onPrimary.withValues(alpha: 0.8), size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            data.totalWealth.toPeso(),
            style: TextStyle(color: c.onPrimary, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.5),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildMiniStat(context, 'Today Revenue', data.todayRevenue.toPeso()),
              const Spacer(),
              _buildMiniStat(context, 'Sales', '${data.todaySalesCount}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(BuildContext context, String label, String value) {
    final c = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: c.onPrimary.withValues(alpha: 0.7), fontSize: 11)),
        Text(value, style: TextStyle(color: c.onPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildAssetGrid(BuildContext context, DashboardStats data) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        _StatCard(
          label: 'Cash on Hand',
          value: data.cashOnHand.toPeso(),
          icon: Icons.payments,
          color: Colors.green.shade600,
          bgColor: Colors.green.shade50,
        ),
        _StatCard(
          label: 'Pending Utang',
          value: data.pendingUtang.toPeso(),
          icon: Icons.credit_card_off,
          color: Colors.orange.shade700,
          bgColor: Colors.orange.shade50,
        ),
        _StatCard(
          label: 'Inventory Value',
          value: data.inventoryValue.toPeso(),
          icon: Icons.inventory_2,
          color: Colors.blue.shade600,
          bgColor: Colors.blue.shade50,
        ),
        _StatCard(
          label: 'Digital Wallets',
          value: data.walletBalance.toPeso(),
          icon: Icons.smartphone,
          color: Colors.purple.shade600,
          bgColor: Colors.purple.shade50,
        ),
      ],
    );
  }
}

// ─── Stat Card Widget ───
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? color.withValues(alpha: 0.15) : bgColor;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: textColor.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }
}

// ─── Quick Action Button ───
class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, color: color, size: 20),
      label: Text(label),
      onPressed: onTap,
    );
  }
}

// ─── Alert Section ───
class _AlertSection extends ConsumerWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<AlertItem> items;
  final String emptyMessage;
  final VoidCallback? onTap;

  const _AlertSection({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.items,
    required this.emptyMessage,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 22),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const Spacer(),
                if (items.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('${items.length}', style: TextStyle(color: iconColor, fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(emptyMessage, style: TextStyle(color: c.onSurface.withValues(alpha: 0.6))),
                ),
              )
            else
              ...items.take(5).map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Expanded(child: Text(item.name, style: const TextStyle(fontSize: 13))),
                        Text(item.detail, style: TextStyle(fontSize: 12, color: iconColor, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}

