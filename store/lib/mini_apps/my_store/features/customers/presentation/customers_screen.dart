import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:my_store/shared/extensions/context_extensions.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';
import '../data/customer_repository.dart';
import '../../activities/data/activity_providers.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/shared/extensions/date_extensions.dart';

class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(customersListProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      body: customers.when(
        data: (list) => list.isEmpty
            ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.people_outline, size: 64, color: context.colors.outline),
                const SizedBox(height: 16),
                Text('No customers yet', style: context.textStyles.titleMedium),
              ]))
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final c = list[i];
                  return Card(child: ListTile(
                    leading: CircleAvatar(child: Text(c.name[0].toUpperCase())),
                    title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(c.phone ?? 'No phone', style: TextStyle(color: context.colors.outline)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.history_edu_outlined, color: Colors.blue),
                          tooltip: 'Credit History',
                          onPressed: () => _showCustomerHistory(context, ref, c),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => _confirmArchive(context, ref, c),
                        ),
                      ],
                    ),
                  ));
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context, ref),
        icon: const Icon(Icons.person_add),
        label: const Text('Add Customer'),
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('New Customer'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name *'), textCapitalization: TextCapitalization.words, autofocus: true),
        const SizedBox(height: 12),
        TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone (optional)'), keyboardType: TextInputType.phone),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(onPressed: () async {
          if (nameCtrl.text.trim().isEmpty) return;
          final repo = ref.read(customerRepositoryProvider);
          final logger = ref.read(activityLoggerProvider);
          await repo.insertCustomer(CustomersCompanion.insert(
            name: nameCtrl.text.trim(),
            phone: Value(phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim()),
          ));
          await logger.logCredits('created', 'Added customer: ${nameCtrl.text.trim()}');
          if (ctx.mounted) Navigator.pop(ctx);
        }, child: const Text('Create')),
      ],
    ));
  }

  Future<void> _confirmArchive(BuildContext context, WidgetRef ref, Customer customer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Customer?'),
        content: Text('Are you sure you want to remove ${customer.name}? This will hide them from future transactions, but their past credit history will remain.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true), 
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref.read(customerRepositoryProvider).archiveCustomer(customer.id);
      if (context.mounted) context.showSnack('Customer removed');
    }
  }

  void _showCustomerHistory(BuildContext context, WidgetRef ref, Customer customer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _CustomerHistorySheet(customer: customer),
    );
  }
}

class _CustomerHistorySheet extends ConsumerWidget {
  final Customer customer;
  const _CustomerHistorySheet({required this.customer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final logsFuture = (db.select(db.activityLogs)
          ..where((l) => l.description.like('%${customer.name}%') & l.module.equals('credits'))
          ..orderBy([(a) => OrderingTerm.desc(a.timestamp)]))
        .get();

    return Container(
      padding: const EdgeInsets.all(24),
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Audit: ${customer.name}', style: context.textStyles.titleLarge),
              const Spacer(),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          const Divider(),
          Expanded(
            child: FutureBuilder<List<ActivityLog>>(
              future: logsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                final logs = snapshot.data ?? [];
                if (logs.isEmpty) return const Center(child: Text('No credit activity found for this customer.'));
                
                return ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (ctx, i) {
                    final log = logs[i];
                    return ListTile(
                      leading: Icon(log.action == 'payment' ? Icons.payments_outlined : Icons.info_outline, color: log.action == 'payment' ? Colors.green : Colors.blue),
                      title: Text(log.description),
                      subtitle: Text(log.timestamp.toRelative()),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
