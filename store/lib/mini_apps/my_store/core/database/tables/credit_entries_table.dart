import 'package:drift/drift.dart';
import 'customers_table.dart';
import 'transactions_table.dart';

/// Credit/Utang entries linking a customer to a credit transaction
@TableIndex(name: 'idx_credit_customer', columns: {#customerId})
@TableIndex(name: 'idx_credit_status', columns: {#status})
class CreditEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get customerId => integer().references(Customers, #id)();
  IntColumn get transactionId => integer().references(Transactions, #id)();
  RealColumn get totalAmount => real()();
  RealColumn get amountPaid => real().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('open'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
}
