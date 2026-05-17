import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import 'package:my_store/shared/extensions/date_extensions.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';
import 'package:drift/drift.dart' hide Column;

class MiniAppActivityScreen extends ConsumerWidget {
  final String title;
  final List<String> modules;
  final Widget Function(BuildContext, ActivityLog)? deepLinkHandler;

  const MiniAppActivityScreen({
    super.key,
    required this.title,
    required this.modules,
    this.deepLinkHandler,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final logsStream = (db.select(db.activityLogs)
          ..where((l) => l.module.isIn(modules))
          ..orderBy([(a) => OrderingTerm.desc(a.timestamp)])
          ..limit(100))
        .watch();

    final c = context.colors;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: StreamBuilder<List<ActivityLog>>(
        stream: logsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history_rounded, size: 64, color: c.outline),
                  const SizedBox(height: 16),
                  Text('No activity recorded yet', style: context.textStyles.titleMedium),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final log = list[i];
              return _ActivityLogTile(
                log: log,
                onTap: () {
                  if (deepLinkHandler != null) {
                    deepLinkHandler!(context, log);
                  } else {
                    context.showSnack(log.description);
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _ActivityLogTile extends StatelessWidget {
  final ActivityLog log;
  final VoidCallback onTap;

  const _ActivityLogTile({required this.log, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final color = _colorForAction(log.action);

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
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_iconForModule(log.module), size: 24, color: color),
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
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          log.action.toUpperCase(),
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: color),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        log.timestamp.toRelative(),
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

  IconData _iconForModule(String module) {
    switch (module) {
      case 'inventory': return Icons.inventory_2_rounded;
      case 'pos': return Icons.point_of_sale_rounded;
      case 'credits': return Icons.credit_card_rounded;
      case 'wallet': return Icons.account_balance_wallet_rounded;
      case 'scheduler': return Icons.calendar_month_rounded;
      case 'cash_flow': return Icons.swap_horiz_rounded;
      case 'super_app': return Icons.hub_rounded;
      default: return Icons.info_outline_rounded;
    }
  }

  Color _colorForAction(String action) {
    switch (action) {
      case 'created': return Colors.green;
      case 'updated': return Colors.blue;
      case 'deleted': return Colors.red;
      case 'archived': return Colors.orange;
      case 'sale': return Colors.teal;
      case 'payment': return Colors.purple;
      default: return Colors.grey;
    }
  }
}
