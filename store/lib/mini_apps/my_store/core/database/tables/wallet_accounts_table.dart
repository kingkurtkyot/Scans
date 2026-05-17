import 'package:drift/drift.dart';

/// Digital wallet / cash accounts for financial tracking
@TableIndex(name: 'idx_wallet_platform', columns: {#platform})
class WalletAccounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get platform => text()();  // 'cash', 'gcash', 'paymaya'
  RealColumn get balance => real().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
