import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import 'package:my_store/shared/extensions/num_extensions.dart';
import 'package:my_store/shared/extensions/date_extensions.dart';
import '../data/credits_repository.dart';
import '../../pos/data/pos_repository.dart';
import '../../activities/data/activity_providers.dart';
import '../../customers/presentation/customers_screen.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';
import 'package:my_store/shared/providers/global_configs.dart';

class CreditsScreen extends ConsumerWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final credits = ref.watch(openCreditsProvider);
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Utang Ledger'),
        actions: [
          credits.when(
            data: (list) => IconButton(
              icon: const Icon(Icons.file_download_outlined),
              tooltip: 'Export Ledger',
              onPressed: () => _exportLedger(ref, list),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          IconButton(icon: const Icon(Icons.people), tooltip: 'Customers', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomersScreen()))),
        ],
      ),
      body: credits.when(
        data: (list) {
          if (list.isEmpty) {
            return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.credit_card_off, size: 64, color: c.outline),
              const SizedBox(height: 16),
              Text('No outstanding credits', style: context.textStyles.titleMedium),
              const SizedBox(height: 8),
              Text('All debts are settled! 🎉', style: TextStyle(color: c.outline)),
            ]));
          }
          return ListView.builder(padding: const EdgeInsets.all(12), itemCount: list.length, itemBuilder: (context, i) {
            final cw = list[i];
            final progress = cw.credit.totalAmount > 0 ? (cw.credit.amountPaid / cw.credit.totalAmount).clamp(0.0, 1.0) : 0.0;
            final remaining = cw.credit.totalAmount - cw.credit.amountPaid;
            return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(backgroundColor: c.primaryContainer, child: Text(cw.customer.name[0].toUpperCase(), style: TextStyle(color: c.onPrimaryContainer, fontWeight: FontWeight.w700))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(cw.customer.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  Text('Credit #${cw.credit.id} · ${cw.credit.createdAt.toRelative()}', style: TextStyle(fontSize: 12, color: c.outline)),
                ])),
                PopupMenuButton(
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(value: 'payments', child: ListTile(leading: Icon(Icons.history), title: Text('View Payments'), contentPadding: EdgeInsets.zero)),
                    const PopupMenuItem(value: 'archive', child: ListTile(leading: Icon(Icons.archive_outlined), title: Text('Archive Entry'), contentPadding: EdgeInsets.zero)),
                  ],
                  onSelected: (val) {
                    if (val == 'archive') _confirmArchive(context, ref, cw.credit.id);
                    if (val == 'payments') _showPaymentsHistory(context, ref, cw);
                  },
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(remaining.toPeso(), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: remaining > 0 ? Colors.orange.shade700 : Colors.green.shade600)),
                  Text('of ${cw.credit.totalAmount.toPeso()}', style: TextStyle(fontSize: 11, color: c.outline)),
                ]),
              ]),
              const SizedBox(height: 12),
              ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: c.surfaceContainerHighest, color: progress >= 1.0 ? Colors.green : c.primary)),
              const SizedBox(height: 8),
              Row(children: [
                Text('${(progress * 100).toStringAsFixed(0)}% paid', style: TextStyle(fontSize: 12, color: c.outline)),
                const Spacer(),
                if (remaining > 0) FilledButton.tonal(
                  onPressed: () => _showPaymentDialog(context, ref, cw),
                  child: const Text('Record Payment'),
                ),
              ]),
            ])));
          });
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _confirmArchive(BuildContext context, WidgetRef ref, int id) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Archive Credit?'),
      content: const Text('This will hide the credit entry from the active list.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(onPressed: () async {
          await ref.read(creditsRepositoryProvider).archiveCreditEntry(id);
          if (ctx.mounted) Navigator.pop(ctx);
        }, child: const Text('Archive')),
      ],
    ));
  }

  void _showPaymentsHistory(BuildContext context, WidgetRef ref, CreditWithCustomer cw) {
    showModalBottomSheet(context: context, builder: (ctx) => FutureBuilder<List<CreditPayment>>(
      future: ref.read(creditsRepositoryProvider).getPaymentsForCredit(cw.credit.id),
      builder: (ctx, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final payments = snapshot.data!;
        if (payments.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('No payments recorded yet.')));
        return ListView.builder(
          itemCount: payments.length,
          padding: const EdgeInsets.all(16),
          itemBuilder: (ctx, i) {
            final p = payments[i];
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.payment, size: 20)),
              title: Text(p.amount.toPeso(), style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Via: Method #${p.paymentMethodId} · ${p.createdAt.toRelative()}\n${p.note ?? ""}'),
              isThreeLine: p.note != null,
              trailing: IconButton(
                icon: const Icon(Icons.delete_sweep_outlined, color: Colors.red),
                onPressed: () => _confirmVoidPayment(context, ref, p.id),
              ),
            );
          },
        );
      },
    ));
  }

  void _confirmVoidPayment(BuildContext context, WidgetRef ref, int paymentId) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Void Payment?'),
      content: const Text('This will revert the payment amount from the credit balance and the wallet.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () async {
            await ref.read(creditsRepositoryProvider).voidPayment(paymentId);
            if (ctx.mounted) {
              Navigator.pop(ctx); // Close Dialog
              Navigator.pop(context); // Close BottomSheet to refresh
            }
          }, 
          child: const Text('Void'),
        ),
      ],
    ));
  }

  void _showPaymentDialog(BuildContext context, WidgetRef ref, CreditWithCustomer cw) {
    final amountCtrl = TextEditingController();
    final remaining = cw.credit.totalAmount - cw.credit.amountPaid;
    int? selectedMethodId;
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setState) {
      final methods = ref.watch(paymentMethodsProvider);
      return AlertDialog(
        title: Text('Payment for ${cw.customer.name}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Remaining: ${remaining.toPeso()}', style: TextStyle(color: Theme.of(context).colorScheme.outline)),
          const SizedBox(height: 12),
          TextField(controller: amountCtrl, decoration: const InputDecoration(labelText: 'Amount', prefixIcon: Icon(Icons.payments)), keyboardType: TextInputType.number, autofocus: true),
          const SizedBox(height: 12),
          methods.when(
            data: (m) => DropdownButtonFormField<int>(
              initialValue: selectedMethodId,
              decoration: const InputDecoration(labelText: 'Via'),
              items: m.where((pm) => pm.name.toLowerCase() != 'utang').map((pm) => DropdownMenuItem(value: pm.id, child: Text(pm.name))).toList(),
              onChanged: (v) => setState(() => selectedMethodId = v),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const Text('Error'),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            final amount = double.tryParse(amountCtrl.text);
            if (amount == null || amount <= 0 || selectedMethodId == null) return;
            final repo = ref.read(creditsRepositoryProvider);
            final logger = ref.read(activityLoggerProvider);
            await repo.makePayment(creditEntryId: cw.credit.id, amount: amount.clamp(0, remaining), paymentMethodId: selectedMethodId!);
            await logger.logCredits('payment', '${cw.customer.name} paid ${amount.toPeso()} on Credit #${cw.credit.id}', creditId: cw.credit.id);
            if (ctx.mounted) Navigator.pop(ctx);
          }, child: const Text('Record')),
        ],
      );
    }));
  }

  void _exportLedger(WidgetRef ref, List<CreditWithCustomer> credits) {
    final columns = ['ID', 'Customer', 'Amount', 'Paid', 'Remaining', 'Status', 'Created'];
    final rows = credits.map((cw) => [
      cw.credit.id,
      cw.customer.name,
      cw.credit.totalAmount,
      cw.credit.amountPaid,
      cw.credit.totalAmount - cw.credit.amountPaid,
      cw.credit.status.toUpperCase(),
      cw.credit.createdAt.toIso8601String(),
    ]).toList();

    final exportService = ref.read(exportServiceProvider);
    
    // Show dialog to choose format
    showDialog(
      context: ref.context, 
      builder: (ctx) => AlertDialog(
        title: const Text('Export Utang Ledger'),
        content: const Text('Choose your preferred export format.'),
        actions: [
          TextButton(onPressed: () {
            Navigator.pop(ctx);
            exportService.exportToExcel(fileName: 'Utang_Ledger', columns: columns, rows: rows);
          }, child: const Text('EXCEL')),
          FilledButton(onPressed: () {
            Navigator.pop(ctx);
            exportService.printReport(title: 'Outstanding Credits Report', columns: columns, rows: rows);
          }, child: const Text('PDF REPORT')),
        ],
      )
    );
  }
}
