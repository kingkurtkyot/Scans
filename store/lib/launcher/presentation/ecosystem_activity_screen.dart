import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import 'package:my_store/shared/extensions/date_extensions.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/ledger/data/ledger_repository.dart';
import 'package:my_store/mini_apps/my_store/features/inventory/data/inventory_repository.dart';
import 'package:my_store/mini_apps/my_store/features/pos/presentation/receipt_screen.dart';
import 'package:my_store/mini_apps/my_store/features/inventory/presentation/item_form_screen.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/ledger/presentation/add_transaction_screen.dart';
import 'package:my_store/mini_apps/my_store/features/credits/presentation/credits_screen.dart';
import 'package:my_store/launcher/presentation/super_app_settings_screen.dart';
import 'package:drift/drift.dart' hide Column;

final ecosystemLogsProvider = StreamProvider<List<ActivityLog>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.activityLogs)..orderBy([(a) => OrderingTerm.desc(a.timestamp)])..limit(200)).watch();
});

final ecosystemFilterProvider = StateProvider<String?>((ref) => null);

class EcosystemActivityScreen extends ConsumerWidget {
  const EcosystemActivityScreen({super.key});

  static const _modules = ['inventory', 'pos', 'credits', 'wallet', 'cash_flow', 'scheduler', 'super_app'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(ecosystemLogsProvider);
    final filterModule = ref.watch(ecosystemFilterProvider);
    final c = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ecosystem Audit Trail'),
        centerTitle: true,
        actions: [
          logs.when(
            data: (list) => IconButton(
              icon: const Icon(Icons.file_download_outlined),
              tooltip: 'Export Report',
              onPressed: () => _showExportOptions(context, ref, list),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: Column(children: [
        // ─── Module Filter Chips ─────────────────
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: ListView(
            scrollDirection: Axis.horizontal, 
            padding: const EdgeInsets.symmetric(horizontal: 16), 
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: const Text('All Activities'),
                  selected: filterModule == null,
                  onSelected: (_) => ref.read(ecosystemFilterProvider.notifier).state = null,
                ),
              ),
              ..._modules.map((m) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(m.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  selected: filterModule == m,
                  onSelected: (_) => ref.read(ecosystemFilterProvider.notifier).state = filterModule == m ? null : m,
                  selectedColor: _colorForModule(m).withValues(alpha: 0.2),
                  checkmarkColor: _colorForModule(m),
                ),
              )),
            ],
          ),
        ),

        // ─── Activity List ──────────────────────
        Expanded(child: logs.when(
          data: (list) {
            final filtered = filterModule == null ? list : list.where((l) => l.module == filterModule).toList();
            if (filtered.isEmpty) {
              return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.history_toggle_off_rounded, size: 64, color: c.outline),
                const SizedBox(height: 16),
                Text('No matching activities found', style: context.textStyles.titleMedium),
              ]));
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16), 
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final log = filtered[i];
                return _EcosystemActivityTile(
                  log: log, 
                  onTap: () => _handleDeepLink(context, ref, log),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        )),
      ]),
    );
  }

  void _showExportOptions(BuildContext context, WidgetRef ref, List<ActivityLog> logs) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ListTile(title: Text('Export Audit Trail', style: TextStyle(fontWeight: FontWeight.bold))),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
            title: const Text('Export as PDF Report'),
            subtitle: const Text('Professional A4 document'),
            onTap: () {
              Navigator.pop(ctx);
              _exportLogs(ref, logs, isPdf: true);
            },
          ),
          ListTile(
            leading: const Icon(Icons.table_chart_rounded, color: Colors.green),
            title: const Text('Export as Excel Sheet'),
            subtitle: const Text('Best for calculations'),
            onTap: () {
              Navigator.pop(ctx);
              _exportLogs(ref, logs, isPdf: false);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Future<void> _exportLogs(WidgetRef ref, List<ActivityLog> logs, {required bool isPdf}) async {
    final columns = ['ID', 'Module', 'Action', 'Description', 'Timestamp'];
    final rows = logs.map((l) => [
      l.id,
      l.module.toUpperCase(),
      l.action.toUpperCase(),
      l.description,
      l.timestamp.toIso8601String(),
    ]).toList();

    final exportService = ref.read(exportServiceProvider);
    if (isPdf) {
      await exportService.printReport(title: 'Ecosystem Audit Trail', columns: columns, rows: rows);
    } else {
      await exportService.exportToExcel(fileName: 'Ecosystem_Audit_Trail', columns: columns, rows: rows);
    }
  }

  void _handleDeepLink(BuildContext context, WidgetRef ref, ActivityLog log) {
    if (log.referenceId == null || log.referenceType == null) {
      if (log.module == 'super_app') {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const SuperAppSettingsScreen()));
      } else {
        context.showSnack('Activity: ${log.description}');
      }
      return;
    }

    switch (log.referenceType) {
      case 'transactions':
        Navigator.push(context, MaterialPageRoute(builder: (_) => ReceiptScreen(transactionId: log.referenceId!)));
        break;
      case 'items':
        _navigateToItem(context, ref, log.referenceId!);
        break;
      case 'wallet_ledger':
        _navigateToWalletEntry(context, ref, log.referenceId!);
        break;
      case 'wallet_accounts':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const SuperAppSettingsScreen()));
        break;
      case 'credit_entries':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const CreditsScreen()));
        break;
      case 'schedule_events':
        // Navigate to Scheduler and potentially open the specific event
        Navigator.pushNamed(context, '/scheduler'); 
        break;
      default:
        context.showSnack('Opened: ${log.description}');
    }
  }

  Future<void> _navigateToItem(BuildContext context, WidgetRef ref, int itemId) async {
    final item = await ref.read(inventoryRepositoryProvider).getItemById(itemId);
    if (item != null && context.mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => ItemFormScreen(item: item)));
    }
  }

  Future<void> _navigateToWalletEntry(BuildContext context, WidgetRef ref, int entryId) async {
    final entry = await ref.read(ledgerRepositoryProvider).getEntryById(entryId);
    if (entry != null && context.mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => AddTransactionScreen(entry: entry)));
    }
  }

  Color _colorForModule(String module) {
    switch (module) {
      case 'inventory': return Colors.blue;
      case 'pos': return Colors.teal;
      case 'credits': return Colors.orange;
      case 'wallet': return Colors.purple;
      case 'cash_flow': return Colors.indigo;
      case 'scheduler': return Colors.pink;
      case 'super_app': return Colors.deepPurple;
      default: return Colors.grey;
    }
  }
}

class _EcosystemActivityTile extends StatelessWidget {
  final ActivityLog log;
  final VoidCallback onTap;
  const _EcosystemActivityTile({required this.log, required this.onTap});

  IconData _iconForModule(String module) {
    switch (module) {
      case 'inventory': return Icons.inventory_2_rounded;
      case 'pos': return Icons.point_of_sale_rounded;
      case 'credits': return Icons.credit_card_rounded;
      case 'wallet': return Icons.account_balance_wallet_rounded;
      case 'cash_flow': return Icons.swap_horiz_rounded;
      case 'scheduler': return Icons.calendar_month_rounded;
      case 'super_app': return Icons.hub_rounded;
      default: return Icons.info_outline_rounded;
    }
  }

  Color _colorForAction(String action) {
    switch (action) {
      case 'created': return Colors.green;
      case 'updated': return Colors.blue;
      case 'archived': return Colors.orange;
      case 'sale': return Colors.teal;
      case 'payment': return Colors.purple;
      case 'void': return Colors.red;
      case 'adjustment': return Colors.amber;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final actionColor = _colorForAction(log.action);
    final moduleColor = _colorForModule(log.module);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.outlineVariant.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: moduleColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_iconForModule(log.module), size: 24, color: moduleColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.description,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: actionColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          log.action.toUpperCase(),
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: actionColor),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${log.module.toUpperCase()} • ${log.timestamp.toRelative()}',
                        style: TextStyle(fontSize: 11, color: c.outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.outline),
          ],
        ),
      ),
    );
  }

  Color _colorForModule(String module) {
    switch (module) {
      case 'inventory': return Colors.blue;
      case 'pos': return Colors.teal;
      case 'credits': return Colors.orange;
      case 'wallet': return Colors.purple;
      case 'cash_flow': return Colors.indigo;
      case 'scheduler': return Colors.pink;
      case 'super_app': return Colors.deepPurple;
      default: return Colors.grey;
    }
  }
}
