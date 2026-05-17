import 'package:drift/drift.dart';
import 'payment_methods_table.dart';
import 'customers_table.dart';

/// Sales transactions
@TableIndex(name: 'idx_transactions_payment', columns: {#paymentMethodId})
@TableIndex(name: 'idx_transactions_customer', columns: {#customerId})
@TableIndex(name: 'idx_transactions_created', columns: {#createdAt})
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get totalAmount => real()();
  IntColumn get paymentMethodId => integer().references(PaymentMethods, #id)();
  IntColumn get customerId => integer().nullable().references(Customers, #id)();
  TextColumn get status => text().withDefault(const Constant('completed'))();
  TextColumn get notes => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
