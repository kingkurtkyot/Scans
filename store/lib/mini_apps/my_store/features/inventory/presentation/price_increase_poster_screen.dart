import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:my_store/shared/extensions/num_extensions.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';
import 'package:my_store/mini_apps/my_store/features/inventory/data/inventory_repository.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PriceIncreasePosterScreen extends ConsumerStatefulWidget {
  const PriceIncreasePosterScreen({super.key});

  @override
  ConsumerState<PriceIncreasePosterScreen> createState() => _PriceIncreasePosterScreenState();
}

class _PriceIncreasePosterScreenState extends ConsumerState<PriceIncreasePosterScreen> {
  final Map<int, double> _newPrices = {};
  DateTime _effectiveDate = DateTime.now().add(const Duration(days: 1));
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final itemsAsync = ref.watch(allItemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Price Increase Poster'),
        actions: [
          if (_newPrices.isNotEmpty)
            FilledButton.icon(
              onPressed: () => _previewPdf(context, itemsAsync.value ?? []),
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Preview Poster'),
              style: FilledButton.styleFrom(
                backgroundColor: c.primaryContainer,
                foregroundColor: c.onPrimaryContainer,
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Header / Instructions
          Container(
            padding: const EdgeInsets.all(16),
            color: c.surfaceContainerLow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Select items and input their new prices. The poster font will dynamically scale to fill the page.', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          labelText: 'Search Items',
                          prefixIcon: Icon(Icons.search),
                          isDense: true,
                        ),
                        onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _effectiveDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (d != null) setState(() => _effectiveDate = d);
                      },
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text('Effective: ${DateFormat('MMM dd, yyyy').format(_effectiveDate)}'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Items List
          Expanded(
            child: itemsAsync.when(
              data: (items) {
                final filtered = items.where((i) => i.name.toLowerCase().contains(_searchQuery)).toList();
                if (filtered.isEmpty) return const Center(child: Text('No items found.'));

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final isSelected = _newPrices.containsKey(item.id);

                    return CheckboxListTile(
                      value: isSelected,
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _newPrices[item.id] = item.sellingPrice;
                            _showPriceEditDialog(item);
                          } else {
                            _newPrices.remove(item.id);
                          }
                        });
                      },
                      title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Current: ${item.sellingPrice.toPeso()}'),
                      secondary: isSelected
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(color: c.primaryContainer, borderRadius: BorderRadius.circular(8)),
                              child: Text(_newPrices[item.id]!.toPeso(), style: TextStyle(fontWeight: FontWeight.w900, color: c.onPrimaryContainer)),
                            )
                          : null,
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }

  void _showPriceEditDialog(Item item) {
    final ctrl = TextEditingController(text: item.sellingPrice.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('New Price for ${item.name}'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'New Price (₱)'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final newP = double.tryParse(ctrl.text);
              if (newP != null) {
                setState(() => _newPrices[item.id] = newP);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _previewPdf(BuildContext context, List<Item> allItems) async {
    final selectedItems = allItems.where((i) => _newPrices.containsKey(i.id)).toList();
    if (selectedItems.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Poster Preview')),
          body: PdfPreview(
            build: (format) async {
              final pdf = await _generatePdfDocument(format, selectedItems, _newPrices, _effectiveDate);
              return pdf.save();
            },
            allowPrinting: true,
            allowSharing: true,
            canChangeOrientation: false,
            canChangePageFormat: false,
          ),
        ),
      ),
    );
  }

  Future<pw.Document> _generatePdfDocument(PdfPageFormat format, List<Item> items, Map<int, double> prices, DateTime effective) async {
    final pdf = pw.Document();

    // Calculate dynamic scaling based on item count to fill the A4 page height
    // A4 height is approx 842 points.
    // We want the items to take up maximum space.
    final double titleSize = 48;
    final double subtitleSize = 24;
    final double baseItemHeight = 700 / (items.isNotEmpty ? items.length : 1);
    final double itemFontSize = baseItemHeight.clamp(14.0, 56.0);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Header Block
              pw.Container(
                alignment: pw.Alignment.center,
                padding: const pw.EdgeInsets.symmetric(vertical: 20),
                decoration: pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(width: 4, color: PdfColors.black)),
                ),
                child: pw.Column(
                  children: [
                    pw.Text('PRICE UPDATE NOTICE', style: pw.TextStyle(fontSize: titleSize, fontWeight: pw.FontWeight.bold, color: PdfColors.red800)),
                    pw.SizedBox(height: 8),
                    pw.Text('Effective Date: ${DateFormat('MMMM dd, yyyy').format(effective)}', style: pw.TextStyle(fontSize: subtitleSize, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ),
              pw.SizedBox(height: 30),

              // Items Block using Flex to fill space
              pw.Expanded(
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly, // This stretches the items!
                  children: items.map((item) {
                    final newPrice = prices[item.id] ?? 0.0;
                    return pw.Container(
                      padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.grey100,
                        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
                        border: pw.Border.all(color: PdfColors.grey400, width: 1.5),
                      ),
                      child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Expanded(child: pw.Text(item.name.toUpperCase(), style: pw.TextStyle(fontSize: itemFontSize, fontWeight: pw.FontWeight.bold))),
                          pw.Text('PHP ${newPrice.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: itemFontSize + 4, fontWeight: pw.FontWeight.bold, color: PdfColors.green800)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

              pw.SizedBox(height: 20),
              pw.Center(
                child: pw.Text('Thank you for your continuous support!', style: pw.TextStyle(fontSize: 16, fontStyle: pw.FontStyle.italic)),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }
}
