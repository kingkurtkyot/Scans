import 'dart:io';
import 'package:excel/excel.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class GlobalExportService {
  final SharedPreferences _prefs;

  GlobalExportService(this._prefs);

  String get _storeName => _prefs.getString('store_name') ?? 'MY STORE';
  String get _header => _prefs.getString('print_header') ?? 'Quality Products & Services';
  String get _footer => _prefs.getString('print_footer') ?? 'Thank you for your business!';
  String get _phone => _prefs.getString('store_phone') ?? '';

  /// Export a list of maps to Excel
  Future<void> exportToExcel({
    required String fileName,
    required List<String> columns,
    required List<List<dynamic>> rows,
  }) async {
    final excel = Excel.createExcel();
    final Sheet sheet = excel['Sheet1'];

    // Header Row
    for (var i = 0; i < columns.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).value = TextCellValue(columns[i]);
    }

    // Data Rows
    for (var r = 0; r < rows.length; r++) {
      for (var c = 0; c < rows[r].length; c++) {
        final val = rows[r][c];
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1)).value = 
            val is num ? DoubleCellValue(val.toDouble()) : TextCellValue(val.toString());
      }
    }

    final bytes = excel.encode();
    if (bytes != null) {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName.xlsx');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles([XFile(file.path)], text: 'Exported $fileName');
    }
  }

  /// Print or Save a professional Receipt PDF
  Future<void> printReceipt({
    required String title,
    required List<Map<String, dynamic>> items,
    required double total,
    double? paid,
    double? change,
    String? customerName,
    String? notes,
  }) async {
    final pdf = pw.Document();
    final dateStr = DateFormat('MMM dd, yyyy HH:mm').format(DateTime.now());

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(_storeName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
                    pw.Text(_header, style: const pw.TextStyle(fontSize: 10)),
                    if (_phone.isNotEmpty) pw.Text('Tel: $_phone', style: const pw.TextStyle(fontSize: 10)),
                    pw.Divider(),
                    pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                    pw.Text(dateStr, style: const pw.TextStyle(fontSize: 9)),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),

              if (customerName != null) ...[
                pw.Text('Customer: $customerName', style: const pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 5),
              ],

              // Table Header
              pw.Row(
                children: [
                  pw.Expanded(flex: 3, child: pw.Text('Item', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                  pw.Expanded(child: pw.Text('Qty', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                  pw.Expanded(child: pw.Text('Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10), textAlign: pw.TextAlign.right)),
                ],
              ),
              pw.Divider(thickness: 0.5),

              // Items
              ...items.map((it) => pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Row(
                  children: [
                    pw.Expanded(flex: 3, child: pw.Text(it['name'], style: const pw.TextStyle(fontSize: 9))),
                    pw.Expanded(child: pw.Text(it['qty'].toString(), style: const pw.TextStyle(fontSize: 9))),
                    pw.Expanded(child: pw.Text(it['total'].toString(), style: const pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.right)),
                  ],
                ),
              )),

              pw.Divider(),

              // Totals
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TOTAL', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                  pw.Text(total.toStringAsFixed(2), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                ],
              ),

              if (paid != null) ...[
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Paid', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(paid.toStringAsFixed(2), style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Change', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(change?.toStringAsFixed(2) ?? '0.00', style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ],

              pw.SizedBox(height: 15),
              if (notes != null) ...[
                pw.Text('Notes: $notes', style: pw.TextStyle(fontSize: 9, fontStyle: pw.FontStyle.italic)),
                pw.SizedBox(height: 10),
              ],

              // Footer
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Divider(),
                    pw.Text(_footer, style: const pw.TextStyle(fontSize: 10), textAlign: pw.TextAlign.center),
                    pw.SizedBox(height: 5),
                    pw.Text('Generated by Super App', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  /// Print a full report PDF (A4 format)
  Future<void> printReport({
    required String title,
    required List<String> columns,
    required List<List<dynamic>> rows,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(_storeName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 20)),
                pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
              ],
            ),
            pw.Text(DateFormat('MMMM dd, yyyy HH:mm').format(DateTime.now()), style: const pw.TextStyle(fontSize: 10)),
            pw.Divider(),
          ],
        ),
        footer: (ctx) => pw.Column(
          children: [
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Page ${ctx.pageNumber} of ${ctx.pagesCount}', style: const pw.TextStyle(fontSize: 10)),
                pw.Text('Ecosystem Audit Report', style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
          ],
        ),
        build: (pw.Context context) {
          return [
            pw.TableHelper.fromTextArray(
              headers: columns,
              data: rows,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
              cellHeight: 30,
              cellAlignments: {
                for (var i = 0; i < columns.length; i++) i: pw.Alignment.centerLeft,
              },
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }
}
