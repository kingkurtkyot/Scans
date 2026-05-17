import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/mini_apps/my_store/features/inventory/data/inventory_repository.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/ledger/data/ledger_repository.dart';
import 'package:my_store/mini_apps/scheduler/core/providers/scheduler_providers.dart';
import 'package:my_store/shared/extensions/num_extensions.dart';

import 'package:my_store/launcher/presentation/ecosystem_activity_screen.dart';

class EcosystemDashboardScreen extends ConsumerWidget {
  const EcosystemDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Fetch Data
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ecosystem Overview'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Activity Logs',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EcosystemActivityScreen())),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // ─── The "Venn Diagram" Visual ───────
            const SizedBox(height: 20),
            SizedBox(
              height: 320,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Left Circle: Store
                  Positioned(
                    left: 0,
                    child: _VennCircle(
                      label: 'My Store',
                      color: Colors.blue.withValues(alpha: 0.6),
                      icon: Icons.storefront_rounded,
                      metrics: _getStoreMetrics(ref),
                    ),
                  ),
                  // Right Circle: Wallet
                  Positioned(
                    right: 0,
                    child: _VennCircle(
                      label: 'Wallet Tracker',
                      color: Colors.teal.withValues(alpha: 0.6),
                      icon: Icons.account_balance_wallet_rounded,
                      metrics: _getWalletMetrics(ref),
                    ),
                  ),
                  // Center: Intersection (Cash Flow)
                  Center(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.indigo.withValues(alpha: 0.8),
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.payments_rounded, color: Colors.white, size: 24),
                          const SizedBox(height: 4),
                          const Text('CASH', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
                          _CashMetric(ref: ref),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // ─── Total Wealth Card ──────────────
            _TotalWealthCard(ref: ref),
            const SizedBox(height: 24),

            // ─── Details Grid ───────────────────
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.5,
              children: [
                _DetailCard(
                  title: 'Inventory Value',
                  value: _getInventoryValue(ref),
                  color: Colors.blue,
                  icon: Icons.inventory_2_outlined,
                ),
                _DetailCard(
                  title: 'Digital Assets',
                  value: _getDigitalAssets(ref),
                  color: Colors.teal,
                  icon: Icons.cell_tower_rounded,
                ),
                _DetailCard(
                  title: 'Store Credits',
                  value: 0.0.toPeso(), // Placeholder for now
                  color: Colors.orange,
                  icon: Icons.people_outline_rounded,
                ),
                _DetailCard(
                  title: 'Net Capital',
                  value: _getTotalCapital(ref),
                  color: Colors.indigo,
                  icon: Icons.account_balance_rounded,
                ),
                _DetailCard(
                  title: 'Active Schedules',
                  value: _getSchedulerCount(ref),
                  color: Colors.deepPurple,
                  icon: Icons.event_available_rounded,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getInventoryValue(WidgetRef ref) {
    final items = ref.watch(allItemsProvider).value ?? [];
    final total = items.fold(0.0, (sum, item) {
      final cp = item.costPrice ?? 0.0;
      final st = item.stock; // It has a default, but let's be safe
      return sum + (cp * st.toDouble());
    });
    return total.toPeso();
  }

  String _getDigitalAssets(WidgetRef ref) {
    final accounts = ref.watch(walletAccountsProvider).value ?? [];
    final total = accounts.where((a) => !a.isDefaultCash).fold(0.0, (sum, a) => sum + a.balance);
    return total.toPeso();
  }

  String _getTotalCapital(WidgetRef ref) {
    final items = ref.watch(allItemsProvider).value ?? [];
    final accounts = ref.watch(walletAccountsProvider).value ?? [];
    final inv = items.fold(0.0, (sum, item) {
      final cp = item.costPrice ?? 0.0;
      final st = item.stock;
      return sum + (cp * st.toDouble());
    });
    final wal = accounts.fold(0.0, (sum, a) => sum + a.balance);
    return (inv + wal).toPeso();
  }

  List<String> _getStoreMetrics(WidgetRef ref) {
    return ['Inventory', 'Sales', 'Stock'];
  }

  List<String> _getWalletMetrics(WidgetRef ref) {
    return ['GCash', 'Maya', 'Digital'];
  }

  String _getSchedulerCount(WidgetRef ref) {
    final events = ref.watch(schedulerProvider).value ?? [];
    final upcoming = events.where((e) => e.parsedDateTime?.isAfter(DateTime.now()) ?? true).length;
    return upcoming.toString();
  }
}

class _VennCircle extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final List<String> metrics;

  const _VennCircle({
    required this.label,
    required this.color,
    required this.icon,
    required this.metrics,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      height: 220,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(height: 8),
          ...metrics.map((m) => Text(m, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 10))),
        ],
      ),
    );
  }
}

class _CashMetric extends ConsumerWidget {
  final WidgetRef ref;
  const _CashMetric({required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(walletAccountsProvider).value ?? [];
    final cash = accounts.where((a) => a.isDefaultCash).fold(0.0, (sum, a) => sum + a.balance);
    return Text(
      cash.toPeso(),
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
    );
  }
}

class _TotalWealthCard extends ConsumerWidget {
  final WidgetRef ref;
  const _TotalWealthCard({required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = Theme.of(context).colorScheme;
    final items = ref.watch(allItemsProvider).value ?? [];
    final accounts = ref.watch(walletAccountsProvider).value ?? [];
    final total = items.fold(0.0, (sum, item) {
      final cp = item.costPrice ?? 0.0;
      final st = item.stock;
      return sum + (cp * st.toDouble());
    }) + accounts.fold(0.0, (sum, a) => sum + a.balance);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [c.primary, c.secondary]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: c.primary.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          const Icon(Icons.account_balance_rounded, color: Colors.white, size: 40),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('TOTAL BUSINESS WEALTH', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 1.2)),
              const SizedBox(height: 4),
              Text(total.toPeso(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 28)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _DetailCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: c.outline, fontSize: 11, fontWeight: FontWeight.w600)),
            ],
          ),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        ],
      ),
    );
  }
}
