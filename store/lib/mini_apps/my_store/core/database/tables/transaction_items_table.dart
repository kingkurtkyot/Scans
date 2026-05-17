import 'package:drift/drift.dart';
import 'transactions_table.dart';
import 'items_table.dart';

/// Individual line items within a transaction
@TableIndex(name: 'idx_tx_items_transaction', columns: {#transactionId})
@TableIndex(name: 'idx_tx_items_item', columns: {#itemId})
class TransactionItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get transactionId => integer().references(Transactions, #id)();
  IntColumn get itemId => integer().references(Items, #id)();
  IntColumn get quantity => integer()();
  RealColumn get unitPrice => real()();
  RealColumn get subtotal => real()();
  RealColumn get depositFee => real().withDefault(const Constant(0))();
}
