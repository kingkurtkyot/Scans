import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_store/mini_apps/my_store/core/services/ai_service.dart';
import 'package:my_store/shared/extensions/error_extensions.dart';
import 'item_form_screen.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import '../../settings/data/settings_repository.dart';
import '../../inventory/data/inventory_repository.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';
import 'package:drift/drift.dart' hide Column;

class SmartRestockScreen extends ConsumerStatefulWidget {
  const SmartRestockScreen({super.key});

  @override
  ConsumerState<SmartRestockScreen> createState() => _SmartRestockScreenState();
}

class _SmartRestockScreenState extends ConsumerState<SmartRestockScreen> {
  bool _loading = false;
  List<RestockMatch> _matches = [];

  Future<void> _scanReceipt() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.camera);
    if (file == null) return;

    setState(() => _loading = true);
    try {
      final apiKey = await ref.read(settingsRepositoryProvider).getValue('gemini_api_key');
      if (apiKey == null) {
        if (mounted) context.showSnack('AI Key not set in Settings', isError: true);
        return;
      }

      final ai = AIService(apiKey: apiKey, modelName: 'gemini-2.5-flash');
      final items = await ai.scanReceipt(file);
      
      final invRepo = ref.read(inventoryRepositoryProvider);
      final allItems = await invRepo.getActiveItems();

      final newMatches = <RestockMatch>[];
      for (final aiItem in items) {
        // Simple name matching (Masterpiece logic could use fuzzy search)
        final match = allItems.firstWhere(
          (i) => i.name.toLowerCase().contains(aiItem.name.toLowerCase()) || 
                 aiItem.name.toLowerCase().contains(i.name.toLowerCase()),
          orElse: () => Item(id: -1, name: aiItem.name, categoryId: -1, sellingPrice: 0, costPrice: 0, stock: 0, reorderLevel: 0, unit: '', isArchived: false, createdAt: DateTime.now(), hasBottleDeposit: false, depositAmount: 0),
        );
        
        newMatches.add(RestockMatch(aiName: aiItem.name, matchedItem: match.id == -1 ? null : match, quantity: aiItem.quantity));
      }

      setState(() => _matches = newMatches);
    } catch (e) {
      if (mounted) context.showSnack(e.toHumanMessage(), isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirmRestock() async {
    final invRepo = ref.read(inventoryRepositoryProvider);
    int count = 0;
    for (final m in _matches) {
      if (m.matchedItem != null) {
        await invRepo.updateItem(m.matchedItem!.id, ItemsCompanion(
          stock: Value(m.matchedItem!.stock + m.quantity),
        ));
        count++;
      }
    }
    if (mounted) {
      context.showSnack('Successfully restocked $count items! 📦');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Restock')),
      body: _loading 
        ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text('Gemini AI is analyzing your receipt...', style: context.textStyles.bodyMedium),
          ]))
        : _matches.isEmpty 
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.receipt_long, size: 64, color: context.colors.outline),
              const SizedBox(height: 16),
              const Text('Take a photo of your supplier receipt to begin.'),
              const SizedBox(height: 24),
              FilledButton.icon(onPressed: _scanReceipt, icon: const Icon(Icons.camera_alt), label: const Text('Scan Receipt')),
            ]))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _matches.length,
              itemBuilder: (context, i) {
                final m = _matches[i];
                return Card(child: ListTile(
                  title: Text(m.aiName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: m.matchedItem != null 
                    ? Text('Matches: ${m.matchedItem!.name}', style: const TextStyle(color: Colors.green))
                    : TextButton.icon(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ItemFormScreen(initialName: m.aiName))),
                        icon: const Icon(Icons.add_business, size: 16),
                        label: const Text('Add to Inventory'),
                      ),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => setState(() => m.quantity = (m.quantity - 1).clamp(0, 999))),
                    Text(m.quantity.toString(), style: context.textStyles.titleMedium),
                    IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => setState(() => m.quantity++)),
                  ]),
                ));
              },
            ),
      bottomNavigationBar: _matches.isEmpty ? null : Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(onPressed: _confirmRestock, child: const Text('Confirm Restock')),
      ),
    );
  }
}

class RestockMatch {
  final String aiName;
  final Item? matchedItem;
  int quantity;
  RestockMatch({required this.aiName, this.matchedItem, required this.quantity});
}
