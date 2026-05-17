import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables/ledger_table.dart';
import 'tables/fee_matrix_table.dart';
import 'tables/wallet_accounts_table.dart';
import 'tables/wallet_settings_table.dart';

part 'wallet_database.g.dart';

@DriftDatabase(tables: [WalletLedger, FeeMatrix, WalletSettings, WalletAccounts])
class WalletDatabase extends _$WalletDatabase {
  WalletDatabase() : super(driftDatabase(name: 'wallet_db'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaults();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(walletSettings);
            await m.addColumn(feeMatrix, feeMatrix.transactionType);
          }
          if (from < 3) {
            await m.createTable(walletAccounts);
            await _seedV3Defaults();
          }
          if (from < 4) {
            await m.addColumn(walletAccounts, walletAccounts.isArchived);
          }
          if (from < 5) {
            await m.addColumn(walletLedger, walletLedger.isArchived);
            await m.addColumn(walletLedger, walletLedger.updatedAt);
          }
        },
      );

  Future<void> _seedDefaults() async {
    await batch((b) {
      // Default GCash style fee matrix for Cash In-Out
      b.insertAll(feeMatrix, [
        FeeMatrixCompanion.insert(minAmount: 1, maxAmount: 1000, fee: 10, transactionType: const Value('Cash In-Out')),
        FeeMatrixCompanion.insert(minAmount: 1001, maxAmount: 2000, fee: 20, transactionType: const Value('Cash In-Out')),
        FeeMatrixCompanion.insert(minAmount: 2001, maxAmount: 3000, fee: 30, transactionType: const Value('Cash In-Out')),
      ]);
      // Seed initial V2 settings
      b.insertAll(walletSettings, [
        WalletSettingsCompanion.insert(key: 'capital', value: '100000'),
        WalletSettingsCompanion.insert(key: 'debt_enabled', value: 'true'),
        WalletSettingsCompanion.insert(key: 'custom_mops', value: 'GCash,Maya,Bank,Cash'),
      ]);
    });
  }

  Future<void> _seedV3Defaults() async {
    await batch((b) {
      b.insertAll(walletAccounts, [
        WalletAccountsCompanion.insert(name: 'Cash on Hand', balance: const Value(50000.0), isDefaultCash: const Value(true), icon: const Value('payments')),
        WalletAccountsCompanion.insert(name: 'GCash', balance: const Value(25000.0), icon: const Value('account_balance_wallet')),
        WalletAccountsCompanion.insert(name: 'Maya', balance: const Value(25000.0), icon: const Value('wallet')),
      ]);
    });
  }
}
