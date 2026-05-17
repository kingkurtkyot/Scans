import 'package:drift/drift.dart';

/// Dynamic payment methods (Cash, Utang, GCash, PayMaya, etc.)
class PaymentMethods extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get iconName => text().withDefault(const Constant('payments'))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get walletAccountId => integer().nullable()();
}
