import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import '../data/inventory_repository.dart';
import '../../activities/data/activity_providers.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:my_store/mini_apps/my_store/core/services/ai_service.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/shared/extensions/error_extensions.dart';
import 'package:my_store/mini_apps/my_store/core/services/activity_logger.dart';
import 'package:my_store/mini_apps/my_store/core/services/rate_limiter.dart';
import 'package:my_store/mini_apps/my_store/core/services/barcode_service.dart';

class ItemFormState {
  final String name;
  final String sellingPrice;
  final String costPrice;
  final String stock;
  final String reorderLevel;
  final String unit;
  final String barcode;
  final String depositAmount;
  final String imagePath;
  final int? categoryId;
  final bool hasBottleDeposit;
  final DateTime? expiryDate;
  final bool saving;

  ItemFormState({
    this.name = '',
    this.sellingPrice = '',
    this.costPrice = '',
    this.stock = '0',
    this.reorderLevel = '5',
    this.unit = 'pcs',
    this.barcode = '',
    this.depositAmount = '0',
    this.imagePath = '',
    this.categoryId,
    this.hasBottleDeposit = false,
    this.expiryDate,
    this.saving = false,
  });

  ItemFormState copyWith({
    String? name,
    String? sellingPrice,
    String? costPrice,
    String? stock,
    String? reorderLevel,
    String? unit,
    String? barcode,
    String? depositAmount,
    String? imagePath,
    int? categoryId,
    bool? hasBottleDeposit,
    DateTime? expiryDate,
    bool? saving,
    bool clearExpiry = false,
  }) {
    return ItemFormState(
      name: name ?? this.name,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      costPrice: costPrice ?? this.costPrice,
      stock: stock ?? this.stock,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      unit: unit ?? this.unit,
      barcode: barcode ?? this.barcode,
      depositAmount: depositAmount ?? this.depositAmount,
      imagePath: imagePath ?? this.imagePath,
      categoryId: categoryId ?? this.categoryId,
      hasBottleDeposit: hasBottleDeposit ?? this.hasBottleDeposit,
      expiryDate: clearExpiry ? null : (expiryDate ?? this.expiryDate),
      saving: saving ?? this.saving,
    );
  }
}

class ItemFormNotifier extends StateNotifier<ItemFormState> {
  final InventoryRepository _repo;
  final ActivityLogger _logger;
  final Item? item;

  ItemFormNotifier(this._repo, this._logger, this.item) : super(ItemFormState()) {
    if (item != null) {
      state = ItemFormState(
        name: item!.name,
        sellingPrice: item!.sellingPrice.toString(),
        costPrice: item!.costPrice?.toString() ?? '',
        stock: item!.stock.toString(),
        reorderLevel: item!.reorderLevel.toString(),
        unit: item!.unit,
        barcode: item!.barcode ?? '',
        depositAmount: item!.depositAmount.toString(),
        categoryId: item!.categoryId,
        hasBottleDeposit: item!.hasBottleDeposit,
        expiryDate: item!.expiryDate,
      );
    }
  }

  void updateField({
    String? name, String? sellingPrice, String? costPrice, String? stock, 
    String? reorderLevel, String? unit, String? barcode, String? depositAmount, 
    String? imagePath, int? categoryId, bool? hasBottleDeposit, 
    DateTime? expiryDate, bool clearExpiry = false,
  }) {
    state = state.copyWith(
      name: name, sellingPrice: sellingPrice, costPrice: costPrice, 
      stock: stock, reorderLevel: reorderLevel, unit: unit, 
      barcode: barcode, depositAmount: depositAmount, imagePath: imagePath,
      categoryId: categoryId, hasBottleDeposit: hasBottleDeposit, 
      expiryDate: expiryDate, clearExpiry: clearExpiry
    );
  }

  Future<void> analyzeWithAI(XFile file, String apiKey) async {
    final ai = AIService(apiKey: apiKey, modelName: 'gemini-2.5-flash');
    try {
      final data = await ai.analyzeProductImage(file);
      
      // Save image to local storage
      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'item_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedFile = await File(file.path).copy('${dir.path}/$fileName');
      
      state = state.copyWith(
        name: data.name,
        sellingPrice: data.price?.toString() ?? state.sellingPrice,
        imagePath: savedFile.path,
      );
    } catch (e) {
      debugPrint('AI Analysis failed: $e');
      rethrow;
    }
  }

  Future<void> save(VoidCallback onSuccess, ValueChanged<String> onError) async {
    await ActionRateLimiter.preventDoubleTap('save_item', () async {
      state = state.copyWith(saving: true);
      try {
        final barcode = state.barcode.trim();
        if (barcode.isNotEmpty) {
          final items = await _repo.getActiveItems();
          final duplicate = items.any((i) => i.barcode == barcode && i.id != item?.id);
          if (duplicate) {
            onError('Barcode already exists on another item!');
            return;
          }
        }

        final companion = ItemsCompanion(
          name: Value(state.name.trim()),
          categoryId: Value(state.categoryId!),
          sellingPrice: Value(double.parse(state.sellingPrice)),
          costPrice: Value(state.costPrice.isNotEmpty ? double.tryParse(state.costPrice) : null),
          stock: Value(int.tryParse(state.stock) ?? 0),
          reorderLevel: Value(int.tryParse(state.reorderLevel) ?? 5),
          unit: Value(state.unit.trim().isEmpty ? 'pcs' : state.unit.trim()),
          barcode: Value(state.barcode.trim().isEmpty ? null : state.barcode.trim()),
          imagePath: Value(state.imagePath.trim().isEmpty ? null : state.imagePath),
          hasBottleDeposit: Value(state.hasBottleDeposit),
          depositAmount: Value(state.hasBottleDeposit ? (double.tryParse(state.depositAmount) ?? 0) : 0),
          expiryDate: Value(state.expiryDate),
          updatedAt: Value(DateTime.now()),
        );

        if (item != null) {
          await _repo.updateItem(item!.id, companion);
          await _logger.logInventory('updated', 'Updated item: ${state.name}', itemId: item!.id);
        } else {
          final id = await _repo.insertItem(companion);
          await _logger.logInventory('created', 'Added item: ${state.name}', itemId: id);
        }
        onSuccess();
      } catch (e) {
        onError(e.toString());
      } finally {
        if (mounted) state = state.copyWith(saving: false);
      }
    });
  }

  Future<void> archive(VoidCallback onSuccess) async {
    if (item == null) return;
    await ActionRateLimiter.preventDoubleTap('archive_item', () async {
      await _repo.archiveItem(item!.id);
      await _logger.logInventory('archived', 'Archived item: ${item!.name}', itemId: item!.id);
      onSuccess();
    });
  }
}

final itemFormProvider = StateNotifierProvider.family.autoDispose<ItemFormNotifier, ItemFormState, Item?>((ref, item) {
  return ItemFormNotifier(ref.watch(inventoryRepositoryProvider), ref.watch(activityLoggerProvider), item);
});

class ItemFormScreen extends ConsumerStatefulWidget {
  final Item? item;
  final String? initialName;
  const ItemFormScreen({super.key, this.item, this.initialName});

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _barcodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _barcodeController.text = widget.item!.barcode ?? '';
    } else if (widget.initialName != null) {
      Future.microtask(() {
        ref.read(itemFormProvider(widget.item).notifier).updateField(name: widget.initialName);
      });
    }
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(itemFormProvider(widget.item));
    final notifier = ref.read(itemFormProvider(widget.item).notifier);
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item != null ? 'Edit Item' : 'New Item'),
        actions: [
          if (widget.item != null)
            IconButton(
              icon: const Icon(Icons.archive_outlined),
              tooltip: 'Archive Item',
              onPressed: () => _archiveItem(context, notifier),
            ),
          IconButton(
            icon: const Icon(Icons.smart_toy, color: Colors.blue),
            tooltip: 'Smart AI Entry',
            onPressed: () async {
              final picker = ImagePicker();
              final file = await picker.pickImage(source: ImageSource.camera);
              if (file != null) {
                final apiKey = ref.read(geminiKeyProvider);
                if (apiKey != null) {
                  try {
                    await notifier.analyzeWithAI(file, apiKey);
                  } catch (e) {
                    if (context.mounted) context.showSnack(e.toHumanMessage(), isError: true);
                  }
                } else {
                  if (context.mounted) context.showSnack('AI Key not set. Add your Gemini API Key for Smart Entry! 🤖', isError: true);
                }
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_a_photo_outlined),
            tooltip: 'Add Photo Manually',
            onPressed: () async {
              final picker = ImagePicker();
              final file = await picker.pickImage(source: ImageSource.gallery);
              if (file != null) {
                // Save locally
                final appDir = await getApplicationDocumentsDirectory();
                final fileName = 'item_${DateTime.now().millisecondsSinceEpoch}.jpg';
                final savedFile = await File(file.path).copy('${appDir.path}/$fileName');
                notifier.updateField(imagePath: savedFile.path);
                if (context.mounted) context.showSnack('Photo added! 📸');
              }
            },
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (state.imagePath.isNotEmpty)
              Container(
                height: 200,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(image: FileImage(File(state.imagePath)), fit: BoxFit.cover),
                ),
              ),
            TextFormField(
              initialValue: state.name,
              onChanged: (v) => notifier.updateField(name: v),
              decoration: const InputDecoration(labelText: 'Product Name *', prefixIcon: Icon(Icons.label)),
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),
            categories.when(
              data: (cats) => DropdownButtonFormField<int>(
                initialValue: state.categoryId,
                decoration: const InputDecoration(labelText: 'Category *', prefixIcon: Icon(Icons.category)),
                items: cats.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                onChanged: (v) => notifier.updateField(categoryId: v),
                validator: (v) => v == null ? 'Select a category' : null,
              ),
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const Text('Error loading categories'),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: TextFormField(
                initialValue: state.sellingPrice,
                onChanged: (v) => notifier.updateField(sellingPrice: v),
                decoration: const InputDecoration(labelText: 'Selling Price *', prefixIcon: Icon(Icons.sell)),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || double.tryParse(v) == null) ? 'Enter a valid price' : null,
              )),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(
                initialValue: state.costPrice,
                onChanged: (v) => notifier.updateField(costPrice: v),
                decoration: const InputDecoration(labelText: 'Cost Price', prefixIcon: Icon(Icons.money)),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || (double.tryParse(v) ?? 0) <= 0) ? 'Enter valid cost' : null,
              )),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: TextFormField(
                initialValue: state.stock,
                onChanged: (v) => notifier.updateField(stock: v),
                decoration: const InputDecoration(labelText: 'Stock', prefixIcon: Icon(Icons.inventory)),
                keyboardType: TextInputType.number,
              )),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(
                initialValue: state.reorderLevel,
                onChanged: (v) => notifier.updateField(reorderLevel: v),
                decoration: const InputDecoration(labelText: 'Reorder Level', prefixIcon: Icon(Icons.warning_amber)),
                keyboardType: TextInputType.number,
              )),
            ]),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: state.unit,
              onChanged: (v) => notifier.updateField(unit: v),
              decoration: const InputDecoration(labelText: 'Unit (pcs, kg, L)', prefixIcon: Icon(Icons.straighten)),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _barcodeController,
              onChanged: (v) => notifier.updateField(barcode: v),
              decoration: InputDecoration(
                labelText: 'Barcode (optional)', 
                prefixIcon: const Icon(Icons.qr_code),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: () async {
                    final code = await BarcodeService.scan(context);
                    if (code != null) {
                      _barcodeController.text = code;
                      notifier.updateField(barcode: code);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: Text(state.expiryDate != null ? 'Expires: ${state.expiryDate!.toLocal().toString().split(' ')[0]}' : 'Set Expiry Date (optional)'),
              trailing: state.expiryDate != null ? IconButton(icon: const Icon(Icons.clear), onPressed: () => notifier.updateField(clearExpiry: true)) : null,
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: state.expiryDate ?? DateTime.now().add(const Duration(days: 30)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                );
                if (date != null) notifier.updateField(expiryDate: date);
              },
            ),
            const Divider(),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Has Bottle Deposit'),
              subtitle: const Text('Add a refundable deposit fee'),
              secondary: const Icon(Icons.local_drink),
              value: state.hasBottleDeposit,
              onChanged: (v) => notifier.updateField(hasBottleDeposit: v),
            ),
            if (state.hasBottleDeposit) ...[
              const SizedBox(height: 8),
              TextFormField(
                initialValue: state.depositAmount,
                onChanged: (v) => notifier.updateField(depositAmount: v),
                decoration: const InputDecoration(labelText: 'Deposit Amount (₱)', prefixIcon: Icon(Icons.monetization_on)),
                keyboardType: TextInputType.number,
              ),
            ],
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: state.saving ? null : () {
                if (_formKey.currentState!.validate()) {
                  notifier.save(
                    () { context.showSnack(widget.item != null ? 'Item updated!' : 'Item added!'); Navigator.pop(context); },
                    (msg) => context.showSnack(msg, isError: true),
                  );
                }
              },
              icon: state.saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save),
              label: Text(widget.item != null ? 'Update Item' : 'Save Item'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _archiveItem(BuildContext context, ItemFormNotifier notifier) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Archive Item?'),
        content: const Text('This item will be hidden from inventory and POS. You can restore it later.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Archive')),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      notifier.archive(() {
        context.showSnack('Item archived');
        Navigator.pop(context);
      });
    }
  }
}
