import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../pos/data/pos_repository.dart';
import '../../customers/data/customer_repository.dart';
import '../pdf_report_service.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pdfService = ref.read(pdfReportServiceProvider);
    final customers = ref.watch(customersListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Professional Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ReportCategory(
            title: 'Sales & Financials',
            icon: Icons.monetization_on,
            children: [
              _ReportTile(
                title: 'Excel Data Export',
                subtitle: 'Export raw data for advanced spreadsheet analysis',
                icon: Icons.table_chart,
                onTap: () => pdfService.exportSalesToExcel(),
              ),
              _ReportTile(
                title: 'End of Day Sales',
                subtitle: 'Daily transaction summary & gross sales',
                icon: Icons.today,
                onTap: () async {
                  final posRepo = ref.read(posRepositoryProvider);
                  final txns = await posRepo.getTodayTransactions();
                  await pdfService.generateEndOfDayReport(txns);
                },
              ),
              _ReportTile(
                title: 'Monthly Performance',
                subtitle: 'Analyze revenue vs cost and net margins',
                icon: Icons.calendar_month,
                onTap: () => pdfService.generateMonthlyProfitReport(),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _ReportCategory(
            title: 'Inventory & Stock',
            icon: Icons.inventory,
            children: [
              _ReportTile(
                title: 'Inventory Valuation',
                subtitle: 'Total retail vs cost value of all stock',
                icon: Icons.assessment,
                onTap: () => pdfService.generateInventoryReport(),
              ),
              _ReportTile(
                title: 'Low Stock Report',
                subtitle: 'Printable shopping list for restocking',
                icon: Icons.shopping_basket,
                onTap: () => pdfService.generateLowStockReport(),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _ReportCategory(
            title: 'Customer Credits (Utang)',
            icon: Icons.people,
            children: [
              customers.when(
                data: (list) => _ReportTile(
                  title: 'Customer Statements',
                  subtitle: 'Generate individual balance ledgers',
                  icon: Icons.receipt_long,
                  onTap: () => _showCustomerSelector(context, ref, list),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCustomerSelector(BuildContext context, WidgetRef ref, List<dynamic> customers) {
    showModalBottomSheet(
      context: context,
      builder: (context) => ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: customers.length,
        itemBuilder: (context, i) {
          final cust = customers[i];
          return ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(cust.name),
            subtitle: Text(cust.phone ?? 'No phone'),
            onTap: () {
              Navigator.pop(context);
              ref.read(pdfReportServiceProvider).generateCreditStatement(cust.id);
            },
          );
        },
      ),
    );
  }
}

class _ReportCategory extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  const _ReportCategory({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(icon, size: 18, color: c.primary),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: c.primary)),
        ]),
        const SizedBox(height: 10),
        Card(
          elevation: 0,
          color: c.surfaceContainerLow,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: c.outlineVariant.withValues(alpha: 0.3))),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _ReportTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ReportTile({required this.title, required this.subtitle, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: onTap,
    );
  }
}
