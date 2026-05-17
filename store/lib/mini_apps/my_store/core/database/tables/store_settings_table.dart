import 'package:drift/drift.dart';

/// Key-value store settings (store name, AI key, preferences)
class StoreSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get key => text().unique()();
  TextColumn get value => text()();
}
