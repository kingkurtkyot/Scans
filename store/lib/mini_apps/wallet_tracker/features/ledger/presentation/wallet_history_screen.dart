import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/extensions/num_extensions.dart';
import 'package:my_store/shared/extensions/date_extensions.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/database/wallet_database.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/ledger/data/ledger_repository.dart';

class WalletHistoryScreen extends ConsumerWidget {
  const WalletHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerListProvider);
    final c = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
        centerTitle: true,
      ),
      body: ledger.when(
        data: (entries) {
          if (entries.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 64, color: c.outline),
                  const SizedBox(height: 16),
                  const Text('No transactions recorded yet'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            itemBuilder: (context, i) {
              final e = entries[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  onTap: () => _showDetail(context, e, c),
                  leading: CircleAvatar(
                    backgroundColor: _getTypeColor(e.type).withValues(alpha: 0.1),
                    child: Icon(_getTypeIcon(e.type), color: _getTypeColor(e.type)),
                  ),
                  title: Text(e.senderRecipient, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${e.type} · ${e.mop}'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(e.amount.toPeso(), style: const TextStyle(fontWeight: FontWeight.w900)),
                      Text(e.date.toRelative(), style: TextStyle(fontSize: 10, color: c.outline)),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _showDetail(BuildContext context, WalletLedgerData e, ColorScheme c) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Transaction Detail', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: c.primary)),
            const Divider(),
            _row('Sender/Recipient', e.senderRecipient),
            _row('Type', e.type),
            _row('Amount', e.amount.toPeso()),
            _row('Fee', e.fee.toPeso()),
            _row('Mode of Payment', e.mop),
            _row('Date', e.date.toReadableWithTime()),
            if (e.refNo != null) _row('Reference No.', e.refNo!),
            if (e.notes != null) _row('Notes', e.notes!),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.check),
                label: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'Cash In': return Colors.green;
      case 'Cash Out': return Colors.orange;
      case 'Expense': return Colors.red;
      default: return Colors.blue;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'Cash In': return Icons.add_circle_outline;
      case 'Cash Out': return Icons.remove_circle_outline;
      case 'Expense': return Icons.shopping_cart_outlined;
      default: return Icons.swap_horiz;
    }
  }
}
