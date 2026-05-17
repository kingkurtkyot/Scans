import 'package:drift/drift.dart';
import 'categories_table.dart';

/// Store inventory items linked to categories
@TableIndex(name: 'idx_items_category', columns: {#categoryId})
@TableIndex(name: 'idx_items_archived', columns: {#isArchived})
class Items extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  IntColumn get categoryId => integer().references(Categories, #id)();
  RealColumn get sellingPrice => real()();
  RealColumn get costPrice => real().nullable()();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  IntColumn get reorderLevel => integer().withDefault(const Constant(5))();
  TextColumn get unit => text().withDefault(const Constant('pcs'))();
  TextColumn get barcode => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  BoolColumn get hasBottleDeposit => boolean().withDefault(const Constant(false))();
  RealColumn get depositAmount => real().withDefault(const Constant(0))();
  DateTimeColumn get expiryDate => dateTime().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}
