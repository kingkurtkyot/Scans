import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';

import 'package:my_store/mini_apps/my_store/core/services/activity_logger.dart';
import 'package:my_store/shared/services/global_sync_service.dart';
import 'package:my_store/mini_apps/my_store/core/services/supabase_service.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/ledger/data/ledger_repository.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/database/wallet_database.dart';

/// Cart item model (not persisted — lives in memory during a sale)
class CartItem {
  final Item item;
  int quantity;
  double get subtotal => item.sellingPrice * quantity;
  double get depositTotal => item.hasBottleDeposit ? item.depositAmount * quantity : 0;
  double get lineTotal => subtotal + depositTotal;

  CartItem({required this.item, this.quantity = 1});
}

/// POS Repository for transaction processing
class POSRepository {
  final AppDatabase _db;
  final ActivityLogger _logger;
  final Ref _ref;

  POSRepository(this._db, this._logger, this._ref);

  void _syncTxn(int id) {
    _ref.read(globalSyncServiceProvider).triggerAutoSync(() => 
      _ref.read(supabaseServiceProvider).syncSingleTransaction(id)
    );
  }

  void _syncItems() {
    _ref.read(globalSyncServiceProvider).triggerAutoSync(() => 
      _ref.read(supabaseServiceProvider).syncItems()
    );
  }

  Future<List<PaymentMethod>> getActivePaymentMethods() =>
      (_db.select(_db.paymentMethods)..where((p) => p.isArchived.equals(false))..orderBy([(p) => OrderingTerm.asc(p.sortOrder)])).get();

  /// Process a completed sale:
  /// 1. Create transaction record
  /// 2. Create transaction_items for each cart item
  /// 3. Create bottle_deposit records for flagged items
  /// 4. Deduct stock from inventory
  /// 5. Update wallet balance if digital payment
  /// Returns the transaction ID
  Future<int> processSale({
    required List<CartItem> cart,
    required int paymentMethodId,
    int? customerId,
    String? notes,
  }) async {
    final totalAmount = cart.fold<double>(0, (sum, ci) => sum + ci.lineTotal);

    return await _db.transaction(() async {
      // 1. Create the transaction
      final txnId = await _db.into(_db.transactions).insert(
        TransactionsCompanion.insert(
          totalAmount: totalAmount,
          paymentMethodId: paymentMethodId,
          customerId: Value(customerId),
          notes: Value(notes),
        ),
      );

      // 2 & 3. Create line items and bottle deposits
      for (final ci in cart) {
        await _db.into(_db.transactionItems).insert(
          TransactionItemsCompanion.insert(
            transactionId: txnId,
            itemId: ci.item.id,
            quantity: ci.quantity,
            unitPrice: ci.item.sellingPrice,
            subtotal: ci.subtotal,
            depositFee: Value(ci.depositTotal),
          ),
        );

        // Bottle deposit record
        if (ci.item.hasBottleDeposit && ci.depositTotal > 0) {
          await _db.into(_db.bottleDeposits).insert(
            BottleDepositsCompanion.insert(
              transactionId: txnId,
              itemId: ci.item.id,
              depositAmount: ci.depositTotal,
            ),
          );
        }

        // 4. Deduct stock
        final currentItem = await (_db.select(_db.items)..where((i) => i.id.equals(ci.item.id))).getSingle();
        final newStock = (currentItem.stock - ci.quantity).clamp(0, 999999);
        await (_db.update(_db.items)..where((i) => i.id.equals(ci.item.id)))
            .write(ItemsCompanion(stock: Value(newStock)));
      }

      // 5. Update Unified Wallet Tracker balances
      final paymentMethod = await (_db.select(_db.paymentMethods)..where((p) => p.id.equals(paymentMethodId))).getSingle();
      final mop = paymentMethod.name; // e.g. "GCash", "Maya", "Cash"
      
      if (mop.toLowerCase() != 'utang') {
        // We call the Wallet Tracker's repository to adjust real-world assets
        try {
          final walletRepo = _ref.read(ledgerRepositoryProvider);
          // A sale is effectively a "Cash In" to the wallet (received money from customer)
          await walletRepo.adjustBalances('Cash In', mop, totalAmount, 0, walletId: paymentMethod.walletAccountId);
          
          // Also log it in the wallet ledger for full history
          await walletRepo.addEntry(WalletLedgerCompanion.insert(
            type: 'Cash In',
            amount: totalAmount,
            fee: 0,
            senderRecipient: 'Store Sale #$txnId',
            mop: mop,
            notes: Value('POS Sale via ${paymentMethod.name}'),
          ));
        } catch (e) {
          // If wallet tracker isn't initialized or fails, we don't want to break the sale
          debugPrint('Wallet Tracker update failed: $e');
        }
      }

      await _logger.logPOS('sale', 'Sale #$txnId via ${paymentMethod.name} — ${totalAmount.toString()}', transactionId: txnId);

      _syncTxn(txnId);
      _syncItems();

      return txnId;
    });
  }

  /// Process a credit (utang) sale — creates both transaction and credit entry
  Future<int> processCreditSale({
    required List<CartItem> cart,
    required int customerId,
    String? notes,
  }) async {
    // Find the "Utang" payment method
    final utangMethod = await (_db.select(_db.paymentMethods)..where((p) => p.name.equals('Utang'))).getSingle();

    final txnId = await processSale(
      cart: cart,
      paymentMethodId: utangMethod.id,
      customerId: customerId,
      notes: notes,
    );

    // Update transaction status to 'credit'
    await (_db.update(_db.transactions)..where((t) => t.id.equals(txnId)))
        .write(const TransactionsCompanion(status: Value('credit')));

    // Create credit entry
    final totalAmount = cart.fold<double>(0, (sum, ci) => sum + ci.lineTotal);
    await _db.into(_db.creditEntries).insert(
      CreditEntriesCompanion.insert(
        customerId: customerId,
        transactionId: txnId,
        totalAmount: totalAmount,
      ),
    );

    return txnId;
  }

  /// Get transaction with its line items
  Future<List<TransactionItem>> getTransactionItems(int transactionId) =>
      (_db.select(_db.transactionItems)..where((ti) => ti.transactionId.equals(transactionId))).get();

  /// Get recent transactions
  Future<List<Transaction>> getRecentTransactions({int limit = 20}) =>
      (_db.select(_db.transactions)
            ..where((t) => t.isArchived.equals(false))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(limit))
          .get();

  /// Get today's transactions for reporting
  Future<List<Transaction>> getTodayTransactions() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    return (_db.select(_db.transactions)
          ..where((t) => t.createdAt.isBiggerOrEqualValue(startOfDay))
          ..where((t) => t.isArchived.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<void> voidTransaction(int txnId) async {
    await _db.transaction(() async {
      final txn = await (_db.select(_db.transactions)..where((t) => t.id.equals(txnId))).getSingle();
      if (txn.isArchived) return;

      // 1. Get items and restore stock
      final items = await getTransactionItems(txnId);
      for (final ti in items) {
        final currentItem = await (_db.select(_db.items)..where((i) => i.id.equals(ti.itemId))).getSingle();
        await (_db.update(_db.items)..where((i) => i.id.equals(ti.itemId)))
            .write(ItemsCompanion(stock: Value(currentItem.stock + ti.quantity)));
      }

      // 2. Revert Wallet Balance
      final paymentMethod = await (_db.select(_db.paymentMethods)..where((p) => p.id.equals(txn.paymentMethodId))).getSingle();
      if (paymentMethod.name.toLowerCase() != 'utang') {
        try {
          final walletRepo = _ref.read(ledgerRepositoryProvider);
          // Revert "Cash In" by passing negative amount
          await walletRepo.adjustBalances('Cash In', paymentMethod.name, -txn.totalAmount, 0, walletId: paymentMethod.walletAccountId);
          
          // Log voiding in wallet ledger
          await walletRepo.addEntry(WalletLedgerCompanion.insert(
            type: 'Cash In',
            amount: -txn.totalAmount,
            fee: 0,
            senderRecipient: 'VOID: Store Sale #$txnId',
            mop: paymentMethod.name,
            notes: const Value('Transaction Voided'),
          ));
        } catch (e) {
          debugPrint('Wallet Reversion failed: $e');
        }
      } else {
        // 3. If Utang, archive the credit entry
        await (_db.update(_db.creditEntries)..where((c) => c.transactionId.equals(txnId)))
            .write(const CreditEntriesCompanion(isArchived: Value(true)));
      }

      // 4. Archive the transaction
      await (_db.update(_db.transactions)..where((t) => t.id.equals(txnId)))
          .write(TransactionsCompanion(
            isArchived: const Value(true), 
            status: const Value('voided'),
            // updatedAt: Value(DateTime.now()) // Enable this after running build_runner
          ));

      await _logger.logPOS('void', 'Voided Sale #$txnId', transactionId: txnId);
      
      _syncTxn(txnId);
      _syncItems();
    });
  }
}

// ─── Providers ───

final posRepositoryProvider = Provider<POSRepository>((ref) {
  final db = ref.watch(databaseProvider);
  final logger = ActivityLogger(db);
  return POSRepository(db, logger, ref);
});

final paymentMethodsProvider = FutureProvider<List<PaymentMethod>>((ref) {
  return ref.watch(posRepositoryProvider).getActivePaymentMethods();
});

/// Cart state notifier — manages the in-memory shopping cart
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(Item item) {
    final index = state.indexWhere((ci) => ci.item.id == item.id);
    if (index >= 0) {
      state[index].quantity++;
      state = [...state]; // trigger rebuild
    } else {
      state = [...state, CartItem(item: item)];
    }
  }

  void removeItem(int itemId) {
    state = state.where((ci) => ci.item.id != itemId).toList();
  }

  void updateQuantity(int itemId, int quantity) {
    if (quantity <= 0) {
      removeItem(itemId);
      return;
    }
    final index = state.indexWhere((ci) => ci.item.id == itemId);
    if (index >= 0) {
      state[index].quantity = quantity;
      state = [...state];
    }
  }

  double get totalAmount => state.fold(0, (sum, ci) => sum + ci.lineTotal);
  double get totalDeposits => state.fold(0, (sum, ci) => sum + ci.depositTotal);
  int get itemCount => state.fold(0, (sum, ci) => sum + ci.quantity);

  void clear() => state = [];
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});
