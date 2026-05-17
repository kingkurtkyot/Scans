import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/extensions/num_extensions.dart';
import 'package:my_store/shared/extensions/date_extensions.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';
import '../data/pos_repository.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';

class ReceiptScreen extends ConsumerWidget {
  final int transactionId;
  final double? paidAmount;
  final double? change;

  const ReceiptScreen({
    super.key, 
    required this.transactionId,
    this.paidAmount,
    this.change,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final database = ref.watch(databaseProvider);
    final storeName = ref.watch(sharedPreferencesProvider).getString('store_name') ?? 'MY STORE';

    return Scaffold(
      appBar: AppBar(title: const Text('Digital Receipt')),
      body: FutureBuilder(
        future: _fetchFullTransaction(database),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final data = snapshot.data!;
          final txn = data['txn'] as Transaction;
          final items = data['items'] as List<Map<String, dynamic>>;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // ─── Thermal Receipt Card ───
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 5)),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(storeName.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: 2, color: Colors.black)),
                      Text(txn.createdAt.toReadableWithTime(), style: const TextStyle(color: Colors.black54, fontSize: 11)),
                      const SizedBox(height: 16),
                      const Text('------------------------------------------', style: TextStyle(color: Colors.black26)),
                      const SizedBox(height: 16),
                      
                      // Itemized List
                      ...items.map((i) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(i['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black)),
                                  Text('${i['quantity']} x ${i['price'].toPeso()}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                ],
                              ),
                            ),
                            Text((i['subtotal'] as double).toPeso(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                          ],
                        ),
                      )),
                      
                      const SizedBox(height: 24),
                      const Text('------------------------------------------', style: TextStyle(color: Colors.black26)),
                      const SizedBox(height: 16),
                      
                      // Summary Section
                      _receiptRow('SUBTOTAL', txn.totalAmount.toPeso()),
                      const SizedBox(height: 8),
                      _receiptRow('TOTAL DUE', txn.totalAmount.toPeso(), isBold: true),
                      const SizedBox(height: 16),
                      
                      // Payment Section
                      if (paidAmount != null) ...[
                        _receiptRow('CASH PAID', paidAmount!.toPeso()),
                        _receiptRow('CHANGE', change!.toPeso(), isBold: true),
                      ] else ...[
                        _receiptRow('PAYMENT', 'COMPLETED', isBold: true),
                      ],
                      
                      const SizedBox(height: 24),
                      const Text('*** THANK YOU! ***', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.black54)),
                      const SizedBox(height: 8),
                      Text('Transaction ID: #$transactionId', style: const TextStyle(fontSize: 10, color: Colors.black26)),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // ─── Post-Sale Actions ───
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                        icon: const Icon(Icons.dashboard_outlined),
                        label: const Text('Dashboard'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          ref.read(exportServiceProvider).printReceipt(
                            title: 'OFFICIAL RECEIPT',
                            items: items.map((it) => {
                              'name': it['name'],
                              'qty': it['quantity'],
                              'total': (it['subtotal'] as double).toPeso(),
                            }).toList(),
                            total: txn.totalAmount,
                            paid: paidAmount,
                            change: change,
                            notes: txn.notes,
                          );
                        },
                        icon: const Icon(Icons.print_outlined),
                        label: const Text('Print Receipt'),
                      ),
                    ),
                  ],
                ),
                if (!txn.isArchived) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Void Transaction?'),
                            content: const Text('This will restore stock and REVERT wallet balances. This action is recorded in audit logs.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                              FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Void Sale'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await ref.read(posRepositoryProvider).voidTransaction(transactionId);
                          if (context.mounted) {
                            context.showSnack('Transaction Voided successfully!');
                            Navigator.pop(context);
                          }
                        }
                      },
                      icon: const Icon(Icons.delete_sweep_outlined, color: Colors.red),
                      label: const Text('Void Transaction', style: TextStyle(color: Colors.red)),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _receiptRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: isBold ? FontWeight.w900 : FontWeight.w500, color: Colors.black)),
        Text(value, style: TextStyle(fontSize: isBold ? 16 : 13, fontWeight: isBold ? FontWeight.w900 : FontWeight.w500, color: Colors.black)),
      ],
    );
  }

  Future<Map<String, dynamic>> _fetchFullTransaction(AppDatabase db) async {
    final txn = await (db.select(db.transactions)..where((t) => t.id.equals(transactionId))).getSingle();
    
    // Join with items to get names
    final itemsData = await (db.select(db.transactionItems).join([
      innerJoin(db.items, db.items.id.equalsExp(db.transactionItems.itemId)),
    ])..where(db.transactionItems.transactionId.equals(transactionId))).get();

    final mappedItems = itemsData.map((row) {
      final item = row.readTable(db.items);
      final tItem = row.readTable(db.transactionItems);
      return {
        'name': item.name,
        'quantity': tItem.quantity,
        'price': tItem.unitPrice,
        'subtotal': tItem.subtotal,
      };
    }).toList();

    return {'txn': txn, 'items': mappedItems};
  }

}
