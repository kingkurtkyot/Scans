import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import '../database/app_database.dart';
import '../providers/core_providers.dart';

class SupabaseService {
  final AppDatabase _db;
  final Ref _ref;
  
  SupabaseService(this._db, this._ref);

  SupabaseClient? get _client => _ref.read(supabaseClientProvider);

  /// Helper to convert DateTime to ISO string
  String? _toIso(DateTime? dt) => dt?.toIso8601String();

  /// Synchronize all My Store tables to the cloud
  Future<void> syncAllData() async {
    final client = _client;
    if (client == null) return;

    debugPrint('Starting My Store Cloud Sync...');

    try {
      // 1. Categories
      final localCats = await _db.select(_db.categories).get();
      if (localCats.isNotEmpty) {
        await client.from('categories').upsert(localCats.map((e) => {
          'id': e.id,
          'name': e.name,
          'icon_name': e.iconName,
          'sort_order': e.sortOrder,
          'is_archived': e.isArchived,
        }).toList());
      }

      // 2. Items
      final localItems = await _db.select(_db.items).get();
      if (localItems.isNotEmpty) {
        await client.from('items').upsert(localItems.map((e) => {
          'id': e.id,
          'category_id': e.categoryId,
          'name': e.name,
          'barcode': e.barcode,
          'cost_price': e.costPrice,
          'selling_price': e.sellingPrice,
          'stock': e.stock,
          'reorder_level': e.reorderLevel,
          'unit': e.unit,
          'image_path': e.imagePath,
          'has_bottle_deposit': e.hasBottleDeposit,
          'bottle_deposit_fee': e.depositAmount,
          'is_archived': e.isArchived,
          'created_at': _toIso(e.createdAt),
          'updated_at': _toIso(e.updatedAt),
        }).toList());
      }

      // 3. Transactions
      final localTxns = await _db.select(_db.transactions).get();
      if (localTxns.isNotEmpty) {
        await client.from('transactions').upsert(localTxns.map((e) => {
          'id': e.id,
          'total_amount': e.totalAmount,
          'payment_method_id': e.paymentMethodId,
          'status': e.status,
          'created_at': _toIso(e.createdAt),
        }).toList());
      }

      // 4. Transaction Items
      final localTxnItems = await _db.select(_db.transactionItems).get();
      if (localTxnItems.isNotEmpty) {
        await client.from('transaction_items').upsert(localTxnItems.map((e) => {
          'id': e.id,
          'transaction_id': e.transactionId,
          'item_id': e.itemId,
          'quantity': e.quantity,
          'price': e.unitPrice,
          'subtotal': e.subtotal,
        }).toList());
      }

      // 5. Store Settings
      final localSettings = await _db.select(_db.storeSettings).get();
      if (localSettings.isNotEmpty) {
        await client.from('store_settings').upsert(localSettings.map((e) => {
          'key': e.key,
          'value': e.value,
        }).toList());
      }

      debugPrint('My Store Cloud Sync Successful');
    } catch (e) {
      debugPrint('My Store Cloud Sync Error: $e');
      rethrow;
    }
  }

  /// Syncs a single transaction and its items
  Future<void> syncSingleTransaction(int txnId) async {
    final client = _client;
    if (client == null) return;

    try {
      final txn = await (_db.select(_db.transactions)..where((t) => t.id.equals(txnId))).getSingle();
      await client.from('transactions').upsert({
        'id': txn.id,
        'total_amount': txn.totalAmount,
        'payment_method_id': txn.paymentMethodId,
        'status': txn.status,
        'created_at': _toIso(txn.createdAt),
      });

      final items = await (_db.select(_db.transactionItems)..where((ti) => ti.transactionId.equals(txnId))).get();
      if (items.isNotEmpty) {
        await client.from('transaction_items').upsert(items.map((e) => {
          'id': e.id,
          'transaction_id': e.transactionId,
          'item_id': e.itemId,
          'quantity': e.quantity,
          'price': e.unitPrice,
          'subtotal': e.subtotal,
        }).toList());
      }
    } catch (e) {
      debugPrint('Sync Transaction Error: $e');
    }
  }

  /// Syncs all items (useful for bulk inventory updates)
  Future<void> syncItems() async {
    final client = _client;
    if (client == null) return;
    final localItems = await _db.select(_db.items).get();
    if (localItems.isEmpty) return;
    
    await client.from('items').upsert(localItems.map((e) => {
      'id': e.id,
      'category_id': e.categoryId,
      'name': e.name,
      'selling_price': e.sellingPrice,
      'stock': e.stock,
      'updated_at': _toIso(e.updatedAt),
    }).toList());
  }
}

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService(
    ref.watch(databaseProvider),
    ref,
  );
});
