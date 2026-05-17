import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/database/wallet_database.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/providers/wallet_providers.dart';

import 'package:my_store/shared/services/global_sync_service.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/services/wallet_supabase_service.dart';

import 'package:my_store/mini_apps/my_store/core/database/app_database.dart' as store_db;
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';

import 'package:my_store/mini_apps/my_store/core/services/activity_logger.dart';

class LedgerRepository {
  final WalletDatabase _db;
  final store_db.AppDatabase _storeDb;
  final Ref _ref;
  final ActivityLogger _logger;

  LedgerRepository(this._db, this._storeDb, this._ref) 
    : _logger = ActivityLogger(_storeDb);

  void _syncLedger(int id) {
    _ref.read(globalSyncServiceProvider).triggerAutoSync(() => 
      _ref.read(walletSupabaseServiceProvider).syncLedgerEntry(id)
    );
  }

  void _syncAll() {
    _ref.read(globalSyncServiceProvider).triggerAutoSync(() => 
      _ref.read(walletSupabaseServiceProvider).syncAllData()
    );
  }

  void _syncAccount(int id) {
    _ref.read(globalSyncServiceProvider).triggerAutoSync(() => 
      _ref.read(walletSupabaseServiceProvider).syncAccount(id)
    );
  }

  // ─── Ledger CRUD ──────────────────────────────────────────────────

  Future<List<WalletLedgerData>> getAllEntries() => _db.select(_db.walletLedger).get();

  Stream<List<WalletLedgerData>> watchAllEntries() => 
      (_db.select(_db.walletLedger)
        ..where((t) => t.isArchived.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.date)])).watch();

  Future<WalletLedgerData?> getEntryById(int id) =>
      (_db.select(_db.walletLedger)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<List<WalletLedgerData>> watchPendingEntries() =>
      (_db.select(_db.walletLedger)
        ..where((t) => t.status.equals('pending'))
        ..orderBy([(t) => OrderingTerm.desc(t.date)])).watch();

  Future<int> addEntry(WalletLedgerCompanion entry) async {
    final id = await _db.into(_db.walletLedger).insert(entry);
    
    // Auto-adjust balances ONLY if already completed (e.g. manual entry or immediate AI fill)
    if (entry.status.value == 'completed') {
      await adjustBalances(
        entry.type.value,
        entry.mop.value,
        entry.amount.value,
        entry.fee.value,
      );
    }
    await _logger.logWallet('created', 'New manual transaction: ${entry.type.value} - ${entry.senderRecipient.value}', entryId: id);
    _syncLedger(id);
    return id;
  }

  Future<bool> updateEntry(WalletLedgerCompanion entry) async {
    final oldEntry = await (_db.select(_db.walletLedger)..where((t) => t.id.equals(entry.id.value))).getSingleOrNull();
    if (oldEntry == null) return false;

    // 1. Revert old balance if it was completed
    if (oldEntry.status == 'completed') {
      await adjustBalances(oldEntry.type, oldEntry.mop, -oldEntry.amount, -oldEntry.fee);
    }

    // 2. Update record
    final rows = await (_db.update(_db.walletLedger)..where((t) => t.id.equals(entry.id.value))).write(
      entry.copyWith(updatedAt: Value(DateTime.now()))
    );

    // 3. Apply new balance if new status is completed
    if (rows > 0) {
      final newEntry = await (_db.select(_db.walletLedger)..where((t) => t.id.equals(entry.id.value))).getSingle();
      if (newEntry.status == 'completed') {
        await adjustBalances(newEntry.status == 'completed' ? newEntry.type : oldEntry.type, newEntry.mop, newEntry.amount, newEntry.fee);
      }
      await _logger.logWallet('updated', 'Updated transaction #${entry.id.value}', entryId: entry.id.value);
      _syncLedger(entry.id.value);
    }
    
    return rows > 0;
  }

  Future<void> confirmEntry(int id) async {
    final entry = await (_db.select(_db.walletLedger)..where((t) => t.id.equals(id))).getSingle();
    if (entry.status == 'completed') return;

    await (_db.update(_db.walletLedger)..where((t) => t.id.equals(id)))
          .write(const WalletLedgerCompanion(status: Value('completed')));
    
    // Trigger balance adjustment upon confirmation
    await adjustBalances(entry.type, entry.mop, entry.amount, entry.fee);
    
    _syncLedger(id);
  }

  Future<void> archiveEntry(int id) async {
    final entry = await (_db.select(_db.walletLedger)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (entry == null || entry.isArchived) return;

    if (entry.status == 'completed') {
      // Revert balance changes
      await adjustBalances(entry.type, entry.mop, -entry.amount, -entry.fee);
    }
    
    await (_db.update(_db.walletLedger)..where((t) => t.id.equals(id)))
        .write(const WalletLedgerCompanion(isArchived: Value(true)));
    
    await _logger.logWallet('archived', 'Archived transaction #$id', entryId: id);
    _syncAll();
  }

  Future<void> deleteAllEntries() => _db.delete(_db.walletLedger).go();

  /// Get entries within a date range (for chart data)
  Future<List<WalletLedgerData>> getEntriesByDateRange(DateTime from, DateTime to) =>
      (_db.select(_db.walletLedger)
        ..where((t) => t.date.isBiggerOrEqualValue(from) & t.date.isSmallerOrEqualValue(to))
        ..orderBy([(t) => OrderingTerm.asc(t.date)])).get();

  /// Check for duplicate (same amount + sender within 2 minutes)
  Future<bool> isDuplicate(double amount, String sender, DateTime timestamp) async {
    final windowStart = timestamp.subtract(const Duration(minutes: 2));
    final windowEnd = timestamp.add(const Duration(minutes: 2));
    final results = await (_db.select(_db.walletLedger)
      ..where((t) =>
          t.amount.equals(amount) &
          t.senderRecipient.equals(sender) &
          t.date.isBiggerOrEqualValue(windowStart) &
          t.date.isSmallerOrEqualValue(windowEnd)))
        .get();
    return results.isNotEmpty;
  }

  // ─── Fee Matrix CRUD ──────────────────────────────────────────────

  Future<List<FeeMatrixData>> getFeeMatrix(String type) =>
      (_db.select(_db.feeMatrix)
        ..where((t) => t.transactionType.equals(type))
        ..orderBy([(t) => OrderingTerm.asc(t.minAmount)])).get();

  Stream<List<FeeMatrixData>> watchFeeMatrix(String type) =>
      (_db.select(_db.feeMatrix)
        ..where((t) => t.transactionType.equals(type))
        ..orderBy([(t) => OrderingTerm.asc(t.minAmount)])).watch();

  Future<double> getFeeForAmount(double amount, String type) async {
    final matrix = await (_db.select(_db.feeMatrix)
          ..where((t) => t.transactionType.equals(type))
          ..where((t) => t.minAmount.isSmallerOrEqualValue(amount))
          ..where((t) => t.maxAmount.isBiggerOrEqualValue(amount)))
        .getSingleOrNull();
    return matrix?.fee ?? 0.0;
  }

  Future<int> addFeeRow(FeeMatrixCompanion row) async {
    final id = await _db.into(_db.feeMatrix).insert(row);
    _syncAll();
    return id;
  }

  Future<bool> updateFeeRow(FeeMatrixCompanion row) async {
    final rows = await (_db.update(_db.feeMatrix)..where((t) => t.id.equals(row.id.value))).write(row);
    if (rows > 0) _syncAll();
    return rows > 0;
  }

  Future<void> deleteFeeRow(int id) async {
    await (_db.delete(_db.feeMatrix)..where((t) => t.id.equals(id))).go();
    _syncAll();
  }

  // ─── Wallet Settings CRUD ──────────────────────────────────────────

  Future<String?> getSetting(String key) async {
    final result = await (_db.select(_db.walletSettings)..where((t) => t.key.equals(key))).getSingleOrNull();
    return result?.value;
  }

  Stream<String?> watchSetting(String key) {
    return (_db.select(_db.walletSettings)..where((t) => t.key.equals(key)))
        .watchSingleOrNull()
        .map((s) => s?.value);
  }

  Future<void> setSetting(String key, String value) async {
    await _db.into(_db.walletSettings).insertOnConflictUpdate(
          WalletSetting(key: key, value: value),
        );
    _syncAll();
  }
  // ─── Wallet Accounts CRUD ──────────────────────────────────────────

  Future<List<WalletAccount>> getAllAccounts({bool includeArchived = true}) async {
    final query = _db.select(_db.walletAccounts);
    if (!includeArchived) query.where((t) => t.isArchived.equals(false));
    return query.get();
  }

  Stream<List<WalletAccount>> watchAllAccounts({bool includeArchived = true}) {
    final query = _db.select(_db.walletAccounts);
    if (!includeArchived) query.where((t) => t.isArchived.equals(false));
    return (query..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();
  }

  Future<void> syncToStore() async {
    try {
      final accounts = await getAllAccounts(includeArchived: true);
      
      for (final a in accounts) {
        // Find if this wallet already has a payment method entry by walletAccountId
        final existing = await (_storeDb.select(_storeDb.paymentMethods)
          ..where((t) => t.walletAccountId.equals(a.id)))
          .getSingleOrNull();

        if (existing != null) {
          await (_storeDb.update(_storeDb.paymentMethods)..where((t) => t.id.equals(existing.id))).write(
            store_db.PaymentMethodsCompanion(
              name: Value(a.name),
              iconName: Value(a.icon ?? 'payments'),
              isDefault: Value(a.isDefaultCash),
              isArchived: Value(a.isArchived),
            )
          );
        } else {
          await _storeDb.into(_storeDb.paymentMethods).insert(
            store_db.PaymentMethodsCompanion.insert(
              name: a.name,
              iconName: Value(a.icon ?? 'payments'),
              isDefault: Value(a.isDefaultCash),
              isArchived: Value(a.isArchived),
              walletAccountId: Value(a.id),
            )
          );
        }
      }
    } catch (e) {
      debugPrint('Sync to store failed: $e');
    }
  }

  Future<int> addAccount(WalletAccountsCompanion account) async {
    final id = await _db.into(_db.walletAccounts).insert(account);
    await _logger.logCashFlow('created', 'Added wallet account: ${account.name.value}', walletId: id);
    _syncAll();
    return id;
  }

  Future<bool> updateAccount(WalletAccountsCompanion account) async {
    final success = await _db.update(_db.walletAccounts).replace(account);
    if (success) {
      await _logger.logCashFlow('updated', 'Updated wallet account: ${account.name.value}', walletId: account.id.value);
      _syncAll();
      await syncToStore();
    }
    return success;
  }

  Future<void> archiveAccount(int id) async {
    final account = await (_db.select(_db.walletAccounts)..where((a) => a.id.equals(id))).getSingle();
    await (_db.update(_db.walletAccounts)..where((a) => a.id.equals(id)))
        .write(const WalletAccountsCompanion(isArchived: Value(true)));
    await _logger.logCashFlow('archived', 'Archived wallet account: ${account.name}', walletId: id);
    _syncAll();
    await syncToStore();
    _syncAccount(id);
  }

  Future<void> logSuperAppAction(String action, String desc) => _logger.logSuperApp(action, desc);

  Future<void> deleteAccount(int id) async {
    await (_db.delete(_db.walletAccounts)..where((t) => t.id.equals(id))).go();
    // We don't delete from store to avoid breaking transaction history, just archive it
    await (_storeDb.update(_storeDb.paymentMethods)
        ..where((t) => t.walletAccountId.equals(id)))
        .write(const store_db.PaymentMethodsCompanion(isArchived: Value(true)));
    _syncAll();
  }

  Future<void> updateAccountBalance(int id, double newBalance) async {
    await (_db.update(_db.walletAccounts)..where((t) => t.id.equals(id)))
        .write(WalletAccountsCompanion(balance: Value(newBalance), updatedAt: Value(DateTime.now())));
    _syncAccount(id);
  }

  Future<void> adjustBalances(String type, String mop, double amount, double fee, {int? walletId, String? notes}) async {
    final accounts = await getAllAccounts();
    final cashWallet = accounts.firstWhere((a) => a.isDefaultCash, orElse: () => accounts.first);
    
    WalletAccount targetWallet;
    if (walletId != null) {
      targetWallet = accounts.firstWhere((a) => a.id == walletId, orElse: () => cashWallet);
    } else {
      targetWallet = accounts.firstWhere((a) => a.name.toLowerCase() == mop.toLowerCase(), orElse: () => cashWallet);
    }

    if (type == 'Cash Out') {
      await updateAccountBalance(targetWallet.id, targetWallet.balance + amount + fee);
      await updateAccountBalance(cashWallet.id, cashWallet.balance - amount);
    } else if (type == 'Cash In' || type == 'Load' || type == 'Bills' || type == 'Bank Transfer') {
      await updateAccountBalance(targetWallet.id, targetWallet.balance - amount);
      await updateAccountBalance(cashWallet.id, cashWallet.balance + amount + fee);
    } else if (type == 'Replenish') {
      await updateAccountBalance(targetWallet.id, targetWallet.balance + amount);
      await updateAccountBalance(cashWallet.id, cashWallet.balance - amount - fee);
    } else if (type == 'Expense') {
      await updateAccountBalance(targetWallet.id, targetWallet.balance - amount - fee);
    } else if (type == 'Transfer') {
      if (targetWallet.id != cashWallet.id) {
        await updateAccountBalance(targetWallet.id, targetWallet.balance - amount - fee);
        await updateAccountBalance(cashWallet.id, cashWallet.balance + amount);
      }
    }
  }
}

final ledgerRepositoryProvider = Provider<LedgerRepository>((ref) {
  final walletDb = ref.watch(walletDatabaseProvider);
  final storeDb = ref.watch(databaseProvider);
  return LedgerRepository(walletDb, storeDb, ref);
});

final ledgerListProvider = StreamProvider<List<WalletLedgerData>>((ref) {
  return ref.watch(ledgerRepositoryProvider).watchAllEntries();
});

final pendingTransactionsProvider = StreamProvider<List<WalletLedgerData>>((ref) {
  return ref.watch(ledgerRepositoryProvider).watchPendingEntries();
});

final feeMatrixProvider = StreamProvider.family<List<FeeMatrixData>, String>((ref, type) {
  return ref.watch(ledgerRepositoryProvider).watchFeeMatrix(type);
});

final walletAccountsProvider = StreamProvider<List<WalletAccount>>((ref) {
  return ref.watch(ledgerRepositoryProvider).watchAllAccounts();
});

final walletSettingProvider = StreamProvider.family<String?, String>((ref, key) {
  return ref.watch(ledgerRepositoryProvider).watchSetting(key);
});
