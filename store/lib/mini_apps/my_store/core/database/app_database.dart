import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:my_store/mini_apps/my_store/core/database/tables/categories_table.dart';
import 'package:my_store/mini_apps/my_store/core/database/tables/items_table.dart';
import 'package:my_store/mini_apps/my_store/core/database/tables/payment_methods_table.dart';
import 'package:my_store/mini_apps/my_store/core/database/tables/transactions_table.dart';
import 'package:my_store/mini_apps/my_store/core/database/tables/transaction_items_table.dart';
import 'package:my_store/mini_apps/my_store/core/database/tables/customers_table.dart';
import 'package:my_store/mini_apps/my_store/core/database/tables/credit_entries_table.dart';
import 'package:my_store/mini_apps/my_store/core/database/tables/credit_payments_table.dart';
import 'package:my_store/mini_apps/my_store/core/database/tables/bottle_deposits_table.dart';
import 'package:my_store/mini_apps/my_store/core/database/tables/wallet_accounts_table.dart';
import 'package:my_store/mini_apps/my_store/core/database/tables/activity_logs_table.dart';
import 'package:my_store/mini_apps/my_store/core/database/tables/store_settings_table.dart';
import 'package:my_store/mini_apps/scheduler/core/database/tables/schedule_events_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Categories,
  Items,
  PaymentMethods,
  Transactions,
  TransactionItems,
  Customers,
  CreditEntries,
  CreditPayments,
  BottleDeposits,
  WalletAccounts,
  ActivityLogs,
  StoreSettings,
  ScheduleEvents,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'my_store_db'));

  /// Named constructor for testing
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaults();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // Development migration: drop and recreate to apply foreign keys and indexes cleanly
            for (final table in allTables) {
              await m.drop(table);
            }
            await m.createAll();
            await _seedDefaults();
          }
          if (from < 3) {
            await m.addColumn(paymentMethods, paymentMethods.walletAccountId);
          }
          if (from < 4) {
            await m.addColumn(creditEntries, creditEntries.isArchived);
            await m.addColumn(creditPayments, creditPayments.isArchived);
            await m.addColumn(creditPayments, creditPayments.updatedAt);
          }
          if (from < 5) {
            await m.createTable(scheduleEvents);
          }
          if (from < 6) {
            await m.addColumn(activityLogs, activityLogs.referenceStringId);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Seed default payment methods and wallet accounts on first launch
  Future<void> _seedDefaults() async {
    await batch((b) {
      // Default payment methods
      b.insertAll(paymentMethods, [
        PaymentMethodsCompanion.insert(
          name: 'Cash',
          iconName: const Value('payments'),
          isDefault: const Value(true),
          sortOrder: const Value(0),
        ),
        PaymentMethodsCompanion.insert(
          name: 'Utang',
          iconName: const Value('credit_card_off'),
          sortOrder: const Value(1),
        ),
        PaymentMethodsCompanion.insert(
          name: 'GCash',
          iconName: const Value('smartphone'),
          sortOrder: const Value(2),
        ),
        PaymentMethodsCompanion.insert(
          name: 'PayMaya',
          iconName: const Value('phone_android'),
          sortOrder: const Value(3),
        ),
      ]);

      // Default wallet accounts
      b.insertAll(walletAccounts, [
        WalletAccountsCompanion.insert(name: 'Cash Register', platform: 'cash'),
        WalletAccountsCompanion.insert(name: 'GCash', platform: 'gcash'),
        WalletAccountsCompanion.insert(name: 'PayMaya', platform: 'paymaya'),
      ]);

      // Default store settings
      b.insertAll(storeSettings, [
        StoreSettingsCompanion.insert(key: 'store_name', value: 'My Store'),
        StoreSettingsCompanion.insert(key: 'ai_api_key', value: ''),
        StoreSettingsCompanion.insert(key: 'ai_model', value: 'gemini-2.5-flash'),
        StoreSettingsCompanion.insert(key: 'onboarding_complete', value: 'false'),
        StoreSettingsCompanion.insert(key: 'receipt_header', value: 'My Store'),
        StoreSettingsCompanion.insert(key: 'receipt_footer', value: 'Thank you for shopping!'),
        StoreSettingsCompanion.insert(key: 'tax_rate', value: '0'),
        StoreSettingsCompanion.insert(key: 'low_stock_threshold', value: '5'),
        StoreSettingsCompanion.insert(key: 'auto_print_receipt', value: 'false'),
      ]);
    });
  }
}
