import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import '../database/wallet_database.dart';
import '../providers/wallet_providers.dart';
import 'package:my_store/shared/providers/global_configs.dart';

class WalletSupabaseService {
  final WalletDatabase _db;
  final Ref _ref;
  
  WalletSupabaseService(this._db, this._ref);

  SupabaseClient? get _client => _ref.read(supabaseClientProvider);

  String? _toIso(DateTime? dt) => dt?.toIso8601String();

  /// Synchronize all Wallet Tracker tables to the cloud
  Future<void> syncAllData() async {
    final client = _client;
    if (client == null) return;

    debugPrint('Starting Wallet Tracker Cloud Sync...');

    try {
      // 1. Ledger
      final localLedger = await _db.select(_db.walletLedger).get();
      if (localLedger.isNotEmpty) {
        await client.from('wallet_ledger').upsert(localLedger.map((e) => {
          'id': e.id,
          'date': _toIso(e.date),
          'ref_no': e.refNo,
          'mobile_no': e.mobileNo,
          'sender_recipient': e.senderRecipient,
          'type': e.type,
          'amount': e.amount,
          'fee': e.fee,
          'mop': e.mop,
          'status': e.status,
          'notes': e.notes,
        }).toList());
      }

      // 2. Fee Matrix
      final localFees = await _db.select(_db.feeMatrix).get();
      if (localFees.isNotEmpty) {
        await client.from('fee_matrix').upsert(localFees.map((e) => {
          'id': e.id,
          'min_amount': e.minAmount,
          'max_amount': e.maxAmount,
          'fee': e.fee,
          'transaction_type': e.transactionType,
        }).toList());
      }

      // 3. Settings
      final localSettings = await _db.select(_db.walletSettings).get();
      if (localSettings.isNotEmpty) {
        await client.from('wallet_settings').upsert(localSettings.map((e) => {
          'key': e.key,
          'value': e.value,
        }).toList());
      }

      // 4. Accounts (Unified Assets)
      final localAccounts = await _db.select(_db.walletAccounts).get();
      if (localAccounts.isNotEmpty) {
        await client.from('wallet_accounts').upsert(localAccounts.map((e) => {
          'id': e.id,
          'name': e.name,
          'balance': e.balance,
          'is_default_cash': e.isDefaultCash,
          'icon': e.icon,
          'updated_at': _toIso(e.updatedAt),
        }).toList());
      }

      debugPrint('Wallet Tracker Cloud Sync Successful');
    } catch (e) {
      debugPrint('Wallet Tracker Cloud Sync Error: $e');
      rethrow;
    }
  }

  /// Syncs a single ledger entry
  Future<void> syncLedgerEntry(int id) async {
    final client = _client;
    if (client == null) return;

    try {
      final entry = await (_db.select(_db.walletLedger)..where((t) => t.id.equals(id))).getSingle();
      await client.from('wallet_ledger').upsert({
        'id': entry.id,
        'date': _toIso(entry.date),
        'ref_no': entry.refNo,
        'mobile_no': entry.mobileNo,
        'sender_recipient': entry.senderRecipient,
        'type': entry.type,
        'amount': entry.amount,
        'fee': entry.fee,
        'mop': entry.mop,
        'status': entry.status,
        'notes': entry.notes,
      });
    } catch (e) {
      debugPrint('Sync Ledger Error: $e');
    }
  }

  /// Syncs a single wallet account
  Future<void> syncAccount(int id) async {
    final client = _client;
    if (client == null) return;
    try {
      final a = await (_db.select(_db.walletAccounts)..where((t) => t.id.equals(id))).getSingle();
      await client.from('wallet_accounts').upsert({
        'id': a.id,
        'name': a.name,
        'balance': a.balance,
        'is_default_cash': a.isDefaultCash,
        'icon': a.icon,
        'updated_at': _toIso(a.updatedAt),
      });
    } catch (e) {
      debugPrint('Sync Account Error: $e');
    }
  }
}

final walletSupabaseServiceProvider = Provider<WalletSupabaseService>((ref) {
  return WalletSupabaseService(
    ref.watch(walletDatabaseProvider),
    ref,
  );
});
