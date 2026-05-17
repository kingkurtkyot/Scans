import 'package:drift/drift.dart';

/// Centralized audit trail for every system action
@TableIndex(name: 'idx_activity_module', columns: {#module})
@TableIndex(name: 'idx_activity_action', columns: {#action})
class ActivityLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get module => text()();       // 'inventory', 'pos', 'credits', 'settings', 'cash_flow'
  TextColumn get action => text()();       // 'created', 'updated', 'archived', 'sale', 'payment', 'refund'
  TextColumn get description => text()();  // Human-readable, e.g. "Added Item: Coke 1.5L"
  IntColumn get referenceId => integer().nullable()();   // FK to related record (Int)
  TextColumn get referenceStringId => text().nullable()(); // FK to related record (String)
  TextColumn get referenceType => text().nullable()();   // Table name for deep-link routing
  DateTimeColumn get timestamp => dateTime().withDefault(currentDateAndTime)();
}
