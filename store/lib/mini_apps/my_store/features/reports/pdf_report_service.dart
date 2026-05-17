import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:excel/excel.dart' as xl;
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';
import 'package:my_store/shared/extensions/num_extensions.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:drift/drift.dart';

class PdfReportService {
  final AppDatabase _db;

  PdfReportService(this._db);

  Future<List<Transaction>> getTodayTransactions(DateTime startOfDay) async {
    // Drift stores DateTime as unix epoch millis; use a raw Dart filter as fallback
    final all = await (_db.select(_db.transactions)
          ..where((t) => t.isArchived.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
    return all.where((t) => !t.createdAt.isBefore(startOfDay)).toList();
  }

  Future<void> generateEndOfDayReport(List<Transaction> todayTransactions) async {
    final doc = pw.Document();

    final totalSales = todayTransactions.fold<double>(0, (sum, t) => sum + t.totalAmount);
    final txnCount = todayTransactions.length;
    final dateStr = DateFormat('MMMM d, yyyy').format(DateTime.now());

    // Load payment method names for nicer display
    final methods = await (_db.select(_db.paymentMethods)).get();
    final methodMap = {for (final m in methods) m.id: m.name};

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('My Store', style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Text('End of Day Sales Report', style: pw.TextStyle(fontSize: 20, color: PdfColors.grey700)),
              pw.Text('Date: $dateStr', style: const pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 32),

              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: const pw.BoxDecoration(
                  color: PdfColors.grey200,
                  borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Total Transactions', style: const pw.TextStyle(fontSize: 14)),
                        pw.Text('$txnCount', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('Gross Sales', style: const pw.TextStyle(fontSize: 14)),
                        pw.Text(totalSales.toPeso(), style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.green700)),
                      ],
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 32),
              pw.Text('Transaction Log', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Divider(),
              pw.SizedBox(height: 8),

              pw.TableHelper.fromTextArray(
                context: context,
                headers: ['ID', 'Time', 'Method', 'Status', 'Total'],
                data: todayTransactions.map((t) {
                  final time = DateFormat('hh:mm a').format(t.createdAt);
                  return [
                    '#${t.id}',
                    time,
                    methodMap[t.paymentMethodId] ?? 'Unknown',
                    t.status.toUpperCase(),
                    t.totalAmount.toPeso(),
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                rowDecoration: const pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5)),
                ),
                cellAlignment: pw.Alignment.centerLeft,
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'End_Of_Day_Report_$dateStr.pdf',
    );
  }

  Future<void> generateInventoryReport() async {
    final doc = pw.Document();
    final items = await (_db.select(_db.items)..where((i) => i.isArchived.equals(false))).get();
    final categories = await (_db.select(_db.categories)).get();
    final categoryMap = {for (final c in categories) c.id: c.name};

    final totalCost = items.fold<double>(0, (sum, i) => sum + ((i.costPrice ?? 0) * i.stock));
    final totalSalesValue = items.fold<double>(0, (sum, i) => sum + (i.sellingPrice * i.stock));
    final dateStr = DateFormat('MMMM d, yyyy').format(DateTime.now());

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (context) => pw.Column(children: [
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Text('My Store — Inventory Valuation', style: pw.TextStyle(fontSize: 12, color: PdfColors.grey)),
            pw.Text(dateStr, style: pw.TextStyle(fontSize: 12, color: PdfColors.grey)),
          ]),
          pw.Divider(thickness: 0.5),
          pw.SizedBox(height: 10),
        ]),
        build: (context) => [
          pw.Text('Inventory Summary', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 20),
          pw.Row(children: [
            _buildStatBox('Total Items', '${items.length}', PdfColors.blue700),
            pw.SizedBox(width: 10),
            _buildStatBox('Cost Value', totalCost.toPeso(), PdfColors.orange700),
            pw.SizedBox(width: 10),
            _buildStatBox('Retail Value', totalSalesValue.toPeso(), PdfColors.green700),
          ]),
          pw.SizedBox(height: 30),
          pw.TableHelper.fromTextArray(
            headers: ['Category', 'Item Name', 'Stock', 'Cost', 'Retail', 'Total (Retail)'],
            data: items.map((i) => [
              categoryMap[i.categoryId] ?? 'Uncategorized',
              i.name,
              '${i.stock} ${i.unit}',
              (i.costPrice ?? 0).toPeso(),
              i.sellingPrice.toPeso(),
              (i.sellingPrice * i.stock).toPeso(),
            ]).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey900),
            cellAlignment: pw.Alignment.centerLeft,
            cellAlignments: {
              2: pw.Alignment.centerRight,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerRight,
              5: pw.Alignment.centerRight,
            },
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Inventory_Valuation_$dateStr.pdf',
    );
  }

  Future<void> generateCreditStatement(int customerId) async {
    final doc = pw.Document();
    final customer = await (_db.select(_db.customers)..where((c) => c.id.equals(customerId))).getSingle();
    final credits = await (_db.select(_db.creditEntries)..where((c) => c.customerId.equals(customerId))).get();
    final payments = await (_db.select(_db.creditPayments)..where((p) => p.creditEntryId.isIn(credits.map((c) => c.id)))).get();
    
    final totalUtang = credits.fold<double>(0, (sum, c) => sum + c.totalAmount);
    final totalPaid = payments.fold<double>(0, (sum, p) => sum + p.amount);
    final balance = totalUtang - totalPaid;
    final dateStr = DateFormat('MMMM d, yyyy').format(DateTime.now());

    // Merge transactions and payments into a single chronological ledger
    final ledger = [
      ...credits.map((c) => {'type': 'BORROWED', 'date': c.createdAt, 'ref': '#${c.transactionId}', 'amount': c.totalAmount}),
      ...payments.map((p) => {'type': 'PAYMENT', 'date': p.createdAt, 'ref': 'Ref: ${p.id}', 'amount': p.amount}),
    ]..sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text('My Store', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.Text('Credit Statement', style: pw.TextStyle(fontSize: 16, color: PdfColors.grey700)),
            ]),
            pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
              pw.Text('Statement Date: $dateStr'),
              pw.Text('Customer ID: ${customer.id}', style: const pw.TextStyle(fontSize: 10)),
            ]),
          ]),
          pw.SizedBox(height: 40),
          pw.Text('Bill To:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text(customer.name, style: pw.TextStyle(fontSize: 18)),
          if (customer.phone != null) pw.Text('Phone: ${customer.phone}'),
          pw.SizedBox(height: 30),
          pw.Container(
            padding: const pw.EdgeInsets.all(15),
            decoration: const pw.BoxDecoration(color: PdfColors.grey200, borderRadius: pw.BorderRadius.all(pw.Radius.circular(8))),
            child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceAround, children: [
              _buildSimpleStat('Total Borrowed', totalUtang.toPeso()),
              _buildSimpleStat('Total Paid', totalPaid.toPeso()),
              _buildSimpleStat('Balance Due', balance.toPeso(), isBold: true, color: balance > 0 ? PdfColors.red700 : PdfColors.green700),
            ]),
          ),
          pw.SizedBox(height: 30),
          pw.Text('Transaction History', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.Divider(),
          pw.TableHelper.fromTextArray(
            headers: ['Date', 'Description', 'Reference', 'Amount'],
            data: ledger.map((l) => [
              DateFormat('MMM d, yyyy').format(l['date'] as DateTime),
              l['type'],
              l['ref'],
              (l['amount'] as num).toPeso(),
            ]).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellAlignment: pw.Alignment.centerLeft,
            cellAlignments: {3: pw.Alignment.centerRight},
          ),
          pw.Spacer(),
          pw.Divider(),
          pw.Center(child: pw.Text('Thank you for your business!', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600))),
        ]),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Credit_Statement_${customer.name}_$dateStr.pdf',
    );
  }

  Future<void> generateMonthlyProfitReport() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final dateStr = DateFormat('MMMM yyyy').format(now);

    final transactions = await (_db.select(_db.transactions)
          ..where((t) => t.createdAt.isBiggerOrEqualValue(startOfMonth) & t.isArchived.equals(false)))
        .get();

    double totalRevenue = 0;
    double totalCost = 0;
    final itemSales = <int, int>{}; // itemId -> quantity
    final itemRevenue = <int, double>{}; // itemId -> revenue

    for (final txn in transactions) {
      totalRevenue += txn.totalAmount;
      final items = await (_db.select(_db.transactionItems)..where((ti) => ti.transactionId.equals(txn.id))).get();
      for (final ti in items) {
        final item = await (_db.select(_db.items)..where((i) => i.id.equals(ti.itemId))).getSingle();
        totalCost += (item.costPrice ?? (item.sellingPrice * 0.8)) * ti.quantity;
        itemSales[ti.itemId] = (itemSales[ti.itemId] ?? 0) + ti.quantity;
        itemRevenue[ti.itemId] = (itemRevenue[ti.itemId] ?? 0) + ti.subtotal;
      }
    }

    final netProfit = totalRevenue - totalCost;

    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        build: (context) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('Monthly Performance Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
          pw.Text('Period: $dateStr', style: const pw.TextStyle(fontSize: 12)),
          pw.SizedBox(height: 30),
          pw.Row(children: [
            _buildStatBox('GROSS REVENUE', totalRevenue.toPeso(), PdfColors.blue700),
            pw.SizedBox(width: 15),
            _buildStatBox('TOTAL COST', totalCost.toPeso(), PdfColors.orange700),
            pw.SizedBox(width: 15),
            _buildStatBox('NET PROFIT', netProfit.toPeso(), netProfit >= 0 ? PdfColors.green700 : PdfColors.red700),
          ]),
          pw.SizedBox(height: 40),
          pw.Text('Profit Analysis', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.Text('Total Transactions: ${transactions.length}'),
          pw.Text('Average Sale Value: ${(transactions.isEmpty ? 0 : totalRevenue / transactions.length).toPeso()}'),
          pw.SizedBox(height: 40),
          pw.Text('Note: Items with no cost price were estimated with an 80% cost factor.', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
          pw.Spacer(),
          pw.Divider(),
          pw.Center(child: pw.Text('Generated by My Store POS', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey400))),
        ]),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Profit_Report_${dateStr.replaceAll(' ', '_')}.pdf',
    );
  }

  pw.Widget _buildSimpleStat(String label, String value, {bool isBold = false, PdfColor? color}) {
    return pw.Column(children: [
      pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
      pw.Text(value, style: pw.TextStyle(fontSize: 14, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal, color: color)),
    ]);
  }

  pw.Widget _buildStatBox(String label, String value, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(border: pw.Border.all(color: color, width: 2), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8))),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 10, color: color, fontWeight: pw.FontWeight.bold)),
          pw.Text(value, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: color)),
        ]),
      ),
    );
  }

  Future<void> exportSalesToExcel() async {
    final transactions = await _db.select(_db.transactions).get();
    final excel = xl.Excel.createExcel();
    final sheet = excel['Sales Report'];
    excel.setDefaultSheet('Sales Report');

    // Headers
    sheet.appendRow([
      xl.TextCellValue('Transaction ID'),
      xl.TextCellValue('Date'),
      xl.TextCellValue('Total Amount'),
      xl.TextCellValue('Payment Method'),
      xl.TextCellValue('Status')
    ]);

    for (final txn in transactions) {
      final date = DateFormat('yyyy-MM-dd HH:mm').format(txn.createdAt);
      sheet.appendRow([
        xl.TextCellValue(txn.id.toString()),
        xl.TextCellValue(date),
        xl.DoubleCellValue(txn.totalAmount),
        xl.TextCellValue(txn.paymentMethodId.toString()),
        xl.TextCellValue(txn.isArchived ? 'Archived' : 'Active')
      ]);
    }

    final fileBytes = excel.save();
    if (fileBytes != null) {
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/sales_export_${DateTime.now().millisecondsSinceEpoch}.xlsx');
      await file.writeAsBytes(fileBytes);
      await Share.shareXFiles([XFile(file.path)], text: 'My Store Sales Export (Excel)');
    }
  }

  Future<void> generateLowStockReport() async {
    final lowStock = await (_db.select(_db.items)..where((i) => i.stock.isSmallerThan(i.reorderLevel) & i.isArchived.equals(false))).get();
    
    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (context) => [
        pw.Header(level: 0, child: pw.Text('Smart Shopping List - Restock Required', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold))),
        pw.SizedBox(height: 20),
        pw.TableHelper.fromTextArray(
          context: context,
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          data: <List<String>>[
            <String>['Item Name', 'Current Stock', 'Min Level', 'Need to Buy', 'Done'],
            ...lowStock.map((i) => [
              i.name,
              i.stock.toString(),
              i.reorderLevel.toString(),
              (i.reorderLevel - i.stock + 5).toString(), // Suggesting min + 5 buffer
              '[  ]',
            ]),
          ],
        ),
        pw.Footer(trailing: pw.Text('Generated on ${DateTime.now().toLocal()}'))
      ],
    ));

    await Printing.layoutPdf(onLayout: (format) => doc.save());
  }
}

final pdfReportServiceProvider = Provider<PdfReportService>((ref) {
  return PdfReportService(ref.watch(databaseProvider));
});
