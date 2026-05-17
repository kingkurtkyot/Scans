import 'package:drift/drift.dart';
import 'transactions_table.dart';
import 'items_table.dart';

/// Bottle deposit tracking per transaction item
@TableIndex(name: 'idx_bottle_transaction', columns: {#transactionId})
@TableIndex(name: 'idx_bottle_item', columns: {#itemId})
class BottleDeposits extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get transactionId => integer().references(Transactions, #id)();
  IntColumn get itemId => integer().references(Items, #id)();
  RealColumn get depositAmount => real()();
  BoolColumn get isReturned => boolean().withDefault(const Constant(false))();
  DateTimeColumn get returnedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
