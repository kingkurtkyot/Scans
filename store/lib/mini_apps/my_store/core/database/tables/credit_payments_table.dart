import 'package:drift/drift.dart';
import 'credit_entries_table.dart';
import 'payment_methods_table.dart';

/// Individual partial payment events against a credit entry
@TableIndex(name: 'idx_credit_payment_entry', columns: {#creditEntryId})
class CreditPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get creditEntryId => integer().references(CreditEntries, #id)();
  RealColumn get amount => real()();
  IntColumn get paymentMethodId => integer().references(PaymentMethods, #id)();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
}
