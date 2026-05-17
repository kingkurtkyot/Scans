import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:my_store/shared/extensions/num_extensions.dart';
import 'package:my_store/shared/extensions/date_extensions.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/database/wallet_database.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/ledger/data/ledger_repository.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/ledger/presentation/add_transaction_screen.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/settings/presentation/wallet_settings_screen.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/notifications/presentation/notification_analyzer_screen.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/ledger/presentation/wallet_history_screen.dart';
import 'package:my_store/shared/widgets/mini_app_activity_screen.dart';

class WalletDashboard extends ConsumerWidget {
  const WalletDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledgerAsync = ref.watch(ledgerListProvider);
    final pendingAsync = ref.watch(pendingTransactionsProvider);
    final accountsAsync = ref.watch(walletAccountsProvider);
    final c = Theme.of(context).colorScheme;
    final pendingCount = pendingAsync.valueOrNull?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallet Tracker'),
        leading: IconButton(
          icon: const Icon(Icons.apps_rounded),
          tooltip: 'Back to Launcher',
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        ),
        actions: [
          // Notification Analyzer with badge
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_active_outlined),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationAnalyzerScreen())),
                tooltip: 'Notification Analyzer',
              ),
              if (pendingCount > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: Text('$pendingCount', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.history_rounded),
            onPressed: () => Navigator.push(
              context, 
              MaterialPageRoute(builder: (_) => const MiniAppActivityScreen(
                title: 'Wallet Activity', 
                modules: ['wallet'],
              )),
            ),
            tooltip: 'Activity Log',
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletSettingsScreen())),
          ),
        ],
      ),
      body: ledgerAsync.when(
        data: (entries) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryCards(entries, accountsAsync.valueOrNull ?? [], c, ref),
              const SizedBox(height: 24),
              _buildAccountBreakdown(accountsAsync.valueOrNull ?? [], c),
              const SizedBox(height: 24),
              _buildChartSection(entries, c),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Recent Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletHistoryScreen())),
                    icon: const Icon(Icons.history, size: 18),
                    label: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildTransactionList(entries, c, ref, context),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New Transaction'),
      ),
    );
  }

  Widget _buildSummaryCards(List<WalletLedgerData> entries, List<WalletAccount> accounts, ColorScheme c, WidgetRef ref) {
    double cashIn = 0, cashOut = 0, totalFees = 0;

    for (final e in entries) {
      if (e.status == 'pending') continue;
      switch (e.type) {
        case 'Cash In': cashIn += e.amount; break;
        case 'Cash Out': cashOut += e.amount; break;
      }
      totalFees += e.fee;
    }

    final totalAssets = accounts.fold<double>(0, (sum, a) => sum + a.balance);

    return Column(
      children: [
        // ─── Capital Banner ───
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Colors.blueAccent, Colors.indigo]),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.blue.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: [
              const Text('TOTAL ASSETS', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 8),
              Text(totalAssets.toPeso(), style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _TrendItem(label: 'Today Profit', value: totalFees.toPeso(), icon: Icons.trending_up, color: Colors.greenAccent),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _StatCard('Cash In', cashIn.toPeso(), Colors.green, Icons.arrow_downward)),
            const SizedBox(width: 12),
            Expanded(child: _StatCard('Cash Out', cashOut.toPeso(), Colors.orange, Icons.arrow_upward)),
          ],
        ),
      ],
    );
  }

  Widget _buildAccountBreakdown(List<WalletAccount> accounts, ColorScheme c) {
    if (accounts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Asset Breakdown', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.2,
          ),
          itemCount: accounts.length,
          itemBuilder: (context, index) {
            final a = accounts[index];
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: c.primary.withValues(alpha: 0.1),
                    child: Icon(_getAccountIcon(a.name), color: c.primary, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(a.name, style: TextStyle(fontSize: 11, color: c.onSurfaceVariant, fontWeight: FontWeight.w600)),
                        Text(a.balance.toPeso(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  IconData _getAccountIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('gcash')) return Icons.account_balance_wallet;
    if (n.contains('maya')) return Icons.wallet;
    if (n.contains('bank')) return Icons.account_balance;
    if (n.contains('cash')) return Icons.payments;
    return Icons.account_balance_wallet_outlined;
  }

  Widget _buildChartSection(List<WalletLedgerData> entries, ColorScheme c) {
    // Group actual transaction volume by last 7 days
    final now = DateTime.now();
    final weekDays = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      return DateTime(day.year, day.month, day.day);
    });

    final Map<int, double> cashInByDay = {};
    final Map<int, double> cashOutByDay = {};

    for (int i = 0; i < 7; i++) {
      cashInByDay[i] = 0;
      cashOutByDay[i] = 0;
    }

    for (final e in entries) {
      if (e.status == 'pending') continue;
      final eDay = DateTime(e.date.year, e.date.month, e.date.day);
      for (int i = 0; i < 7; i++) {
        if (weekDays[i].year == eDay.year && weekDays[i].month == eDay.month && weekDays[i].day == eDay.day) {
          if (e.type == 'Cash In') {
            cashInByDay[i] = (cashInByDay[i] ?? 0) + e.amount;
          } else {
            cashOutByDay[i] = (cashOutByDay[i] ?? 0) + e.amount;
          }
          break;
        }
      }
    }

    final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('7-Day Overview', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: c.onSurface)),
              const Spacer(),
              _LegendDot(color: Colors.green, label: 'In'),
              const SizedBox(width: 12),
              _LegendDot(color: Colors.orange, label: 'Out'),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= 7) return const SizedBox.shrink();
                        final day = weekDays[idx];
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(dayLabels[day.weekday - 1], style: TextStyle(fontSize: 10, color: c.outline)),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(7, (i) {
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: cashInByDay[i] ?? 0,
                        color: Colors.green,
                        width: 10,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                      BarChartRodData(
                        toY: cashOutByDay[i] ?? 0,
                        color: Colors.orange,
                        width: 10,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList(List<WalletLedgerData> entries, ColorScheme c, WidgetRef ref, BuildContext context) {
    final completedEntries = entries.where((e) => e.status != 'pending').toList();
    if (completedEntries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(Icons.receipt_long_outlined, size: 48, color: c.outline),
              const SizedBox(height: 12),
              const Text('No transactions yet'),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: completedEntries.length > 20 ? 20 : completedEntries.length,
      itemBuilder: (context, index) {
        final e = completedEntries[index];
        return Dismissible(
          key: ValueKey(e.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete_outline, color: Colors.red),
          ),
          confirmDismiss: (_) => _confirmDelete(context),
          onDismissed: (_) => ref.read(ledgerRepositoryProvider).archiveEntry(e.id),
          child: Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              onTap: () => _showTransactionDetail(context, e, c),
              leading: CircleAvatar(
                backgroundColor: _getTypeColor(e.type).withValues(alpha: 0.1),
                child: Icon(_getTypeIcon(e.type), color: _getTypeColor(e.type), size: 20),
              ),
              title: Text(e.senderRecipient, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${e.type} · ${e.mop} · ${e.date.toRelative()}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(e.amount.toPeso(), style: const TextStyle(fontWeight: FontWeight.w900)),
                  if (e.fee > 0) Text('+${e.fee.toPeso()} fee', style: TextStyle(fontSize: 10, color: c.outline)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showTransactionDetail(BuildContext context, WalletLedgerData e, ColorScheme c) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: c.outline, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: _getTypeColor(e.type).withValues(alpha: 0.1),
                  child: Icon(_getTypeIcon(e.type), color: _getTypeColor(e.type), size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.senderRecipient, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      Text(e.type, style: TextStyle(color: _getTypeColor(e.type), fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Text(e.amount.toPeso(), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              ],
            ),
            const Divider(height: 32),
            _DetailRow(label: 'Date', value: e.date.toReadableWithTime()),
            _DetailRow(label: 'Service Fee', value: e.fee.toPeso()),
            _DetailRow(label: 'Mode of Payment', value: e.mop),
            if (e.refNo != null && e.refNo!.isNotEmpty) _DetailRow(label: 'Reference No.', value: e.refNo!),
            if (e.mobileNo != null && e.mobileNo!.isNotEmpty) _DetailRow(label: 'Mobile No.', value: e.mobileNo!),
            if (e.notes != null && e.notes!.isNotEmpty) _DetailRow(label: 'Notes', value: e.notes!),
            _DetailRow(label: 'Status', value: e.status),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => AddTransactionScreen(entry: e)),
                      );
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Transaction'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'Cash In': return Colors.green;
      case 'Cash Out': return Colors.orange;
      case 'Expense': return Colors.red;
      case 'Load': return Colors.purple;
      case 'Bills': return Colors.indigo;
      case 'Bank Transfer': return Colors.cyan;
      case 'Replenish': return Colors.teal;
      default: return Colors.blue;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'Cash In': return Icons.add_circle_outline;
      case 'Cash Out': return Icons.remove_circle_outline;
      case 'Load': return Icons.phone_android;
      case 'Bills': return Icons.receipt_long;
      case 'Bank Transfer': return Icons.account_balance;
      case 'Replenish': return Icons.account_balance_wallet;
      case 'Expense': return Icons.shopping_cart;
      default: return Icons.swap_horiz;
    }
  }
}

// ─── Reusable Widgets ─────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _StatCard(this.title, this.value, this.color, this.icon);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? color.withValues(alpha: 0.1) : color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.outline)),
      ],
    );
  }
}

class _TrendItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _TrendItem({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(width: 4),
          Text(value, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: Theme.of(context).colorScheme.outline, fontSize: 13)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}
