import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import 'package:my_store/shared/extensions/num_extensions.dart';
import 'package:my_store/shared/providers/global_configs.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/database/wallet_database.dart';
import 'package:drift/drift.dart' as drift;
import 'package:my_store/mini_apps/wallet_tracker/features/ledger/data/ledger_repository.dart';
import 'package:my_store/launcher/presentation/super_app_settings_screen.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/notifications/presentation/notification_analyzer_screen.dart';

class WalletSettingsScreen extends ConsumerWidget {
  const WalletSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = Theme.of(context).colorScheme;
    final isAI = ref.watch(isAIConfiguredProvider);
    final isCloud = ref.watch(isCloudConfiguredProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Wallet Tracker Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ─── Financial Configuration ────────────
          _SectionHeader(title: 'Financial Configuration', icon: Icons.account_balance_rounded, color: Colors.blue),
          const SizedBox(height: 12),
          _SettingsCard(
            children: [
              ListTile(
                leading: const Icon(Icons.account_balance_wallet_rounded, color: Colors.blue),
                title: const Text('Manage Global Wallets', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Managed in Super App Settings'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SuperAppSettingsScreen())),
              ),
              const Divider(height: 1),
              _DebtFeatureToggleTile(),
            ],
          ),
          const SizedBox(height: 24),

          // ─── Fee Matrix ───────────────────────
          _SectionHeader(title: 'Fee Matrix Rules', icon: Icons.table_chart_rounded, color: Colors.teal),
          const SizedBox(height: 12),
          const _FeeMatrixManager(),
          const SizedBox(height: 24),

          // ─── Notification Analyzer ────────────
          _SectionHeader(title: 'Notification Analyzer', icon: Icons.notifications_active_rounded, color: Colors.deepOrange),
          const SizedBox(height: 12),
          _SettingsCard(
            children: [
              ListTile(
                leading: const Icon(Icons.notifications_active_rounded, color: Colors.deepOrange),
                title: const Text('Auto-Capture Transactions', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Intercept GCash, Maya & bank notifications'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationAnalyzerScreen())),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ─── AI & Cloud Status ────────────────
          _SectionHeader(title: 'AI & Cloud Status', icon: Icons.hub_rounded, color: Colors.purple),
          const SizedBox(height: 12),
          _SettingsCard(
            children: [
              _StatusTile(
                icon: Icons.smart_toy_rounded,
                title: 'AI (Gemini)',
                isActive: isAI,
                activeText: 'Connected',
                inactiveText: 'Not Configured',
              ),
              _StatusTile(
                icon: Icons.cloud_rounded,
                title: 'Cloud (Supabase)',
                isActive: isCloud,
                activeText: 'Connected',
                inactiveText: 'Not Configured',
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  'Configure AI & Cloud in the Super App Settings (launcher gear icon)',
                  style: TextStyle(fontSize: 11, color: c.outline, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ─── Data Management ──────────────────
          _SectionHeader(title: 'Data Management', icon: Icons.storage_rounded, color: Colors.red),
          const SizedBox(height: 12),
          _SettingsCard(
            children: [
              ListTile(
                leading: const Icon(Icons.delete_sweep_rounded, color: Colors.red),
                title: const Text('Clear All Transactions', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Delete all wallet ledger entries'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _confirmWipe(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ─── About ────────────────────────────
          _SectionHeader(title: 'About', icon: Icons.info_outline_rounded, color: Colors.grey),
          const SizedBox(height: 12),
          _SettingsCard(
            children: [
              const ListTile(
                leading: Icon(Icons.account_balance_wallet_rounded, size: 36, color: Colors.teal),
                title: Text('Wallet Tracker', style: TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('v2.0.0 · Digital Wallet Ledger'),
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Future<void> _confirmWipe(BuildContext context, WidgetRef ref) async {
    final ctrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Transactions?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('This will delete ALL wallet transactions. This action cannot be undone.'),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              decoration: const InputDecoration(labelText: 'Type "DELETE" to confirm', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: ctrl,
            builder: (_, value, __) => FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: value.text == 'DELETE' ? () => Navigator.pop(ctx, true) : null,
              child: const Text('WIPE'),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref.read(ledgerRepositoryProvider).deleteAllEntries();
      if (context.mounted) context.showSnack('All transactions deleted.');
    }
  }
}

// ─── Wallet Settings Configuration Tiles ───────────────────────────────────────────────

class _DebtFeatureToggleTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debtAsync = ref.watch(walletSettingProvider('debt_enabled'));
    final isEnabled = debtAsync.value == 'true';

    return SwitchListTile(
      secondary: const Icon(Icons.money_off, color: Colors.orange),
      title: const Text('Enable Debt Tracking', style: TextStyle(fontWeight: FontWeight.w600)),
      subtitle: const Text('Allow transactions to be marked as "Debt/Utang"'),
      value: isEnabled,
      onChanged: (v) {
        ref.read(ledgerRepositoryProvider).setSetting('debt_enabled', v.toString());
      },
    );
  }
}

// ─── Category-Specific Fee Matrix Manager ───────────────────────────────────────────────

class _FeeMatrixManager extends StatefulWidget {
  const _FeeMatrixManager();

  @override
  State<_FeeMatrixManager> createState() => _FeeMatrixManagerState();
}

class _FeeMatrixManagerState extends State<_FeeMatrixManager> {
  String _selectedCategory = 'Cash In-Out';
  final List<String> _categories = ['Cash In-Out', 'Load', 'Bank Transfer', 'Bills'];

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          // Category Selector Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (val) {
                      if (val) setState(() => _selectedCategory = cat);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),
          // Fee List for Category
          _FeeMatrixCategoryList(category: _selectedCategory),
        ],
      ),
    );
  }
}

class _FeeMatrixCategoryList extends ConsumerWidget {
  final String category;
  const _FeeMatrixCategoryList({required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matrixAsync = ref.watch(feeMatrixProvider(category));
    final c = Theme.of(context).colorScheme;

    return Column(
      children: [
        matrixAsync.when(
          data: (rows) {
            if (rows.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No fee brackets configured for this category.'),
              );
            }
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      Expanded(child: Text('Min (₱)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.outline))),
                      Expanded(child: Text('Max (₱)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.outline))),
                      Expanded(child: Text('Fee (₱)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.outline))),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ...rows.map((row) => _FeeRow(row: row)),
              ],
            );
          },
          loading: () => const Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
          error: (e, _) => Padding(padding: const EdgeInsets.all(24), child: Text('Error: $e')),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showAddFeeDialog(context, ref, category),
              icon: const Icon(Icons.add, size: 18),
              label: Text('Add $category Bracket'),
            ),
          ),
        ),
      ],
    );
  }

  void _showAddFeeDialog(BuildContext context, WidgetRef ref, String category) {
    final minCtrl = TextEditingController();
    final maxCtrl = TextEditingController();
    final feeCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add $category Bracket'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: minCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Min Amount (₱)')),
            const SizedBox(height: 12),
            TextField(controller: maxCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Max Amount (₱)')),
            const SizedBox(height: 12),
            TextField(controller: feeCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Fee (₱)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final min = double.tryParse(minCtrl.text);
              final max = double.tryParse(maxCtrl.text);
              final fee = double.tryParse(feeCtrl.text);
              if (min == null || max == null || fee == null) return;
              await ref.read(ledgerRepositoryProvider).addFeeRow(
                FeeMatrixCompanion.insert(minAmount: min, maxAmount: max, fee: fee, transactionType: drift.Value(category)),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _FeeRow extends ConsumerWidget {
  final FeeMatrixData row;
  const _FeeRow({required this.row});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(row.minAmount.toPeso(), style: const TextStyle(fontSize: 13))),
          Expanded(child: Text(row.maxAmount.toPeso(), style: const TextStyle(fontSize: 13))),
          Expanded(child: Text(row.fee.toPeso(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
          SizedBox(
            width: 40,
            child: IconButton(
              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
              onPressed: () => ref.read(ledgerRepositoryProvider).deleteFeeRow(row.id),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Reusable Widgets ─────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  const _SectionHeader({required this.title, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 10),
        Text(title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: color)),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(children: children),
    );
  }
}

class _StatusTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isActive;
  final String activeText;
  final String inactiveText;
  const _StatusTile({required this.icon, required this.title, required this.isActive, required this.activeText, required this.inactiveText});

  @override
  Widget build(BuildContext context) {
    final color = isActive ? Colors.green : Colors.orange;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
        child: Text(isActive ? activeText : inactiveText, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
      ),
    );
  }
}
