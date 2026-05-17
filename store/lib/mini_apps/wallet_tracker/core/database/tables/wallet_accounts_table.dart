import 'package:drift/drift.dart';

/// Tracks specific balances for digital wallets and cash on hand
class WalletAccounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name =>
      text().withLength(min: 1, max: 50)(); // GCash, Maya, Cash on Hand
  RealColumn get balance => real().withDefault(const Constant(0.0))();
  TextColumn get icon => text().nullable()(); // Material icon name
  BoolColumn get isDefaultCash =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
