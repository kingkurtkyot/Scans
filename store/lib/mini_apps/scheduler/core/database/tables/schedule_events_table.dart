import 'package:drift/drift.dart';

/// Table for storing schedule events
@DataClassName('ScheduleEventData')
class ScheduleEvents extends Table {
  TextColumn get id => text()();
  TextColumn get date => text()();
  TextColumn get time => text()();
  TextColumn get dayOfWeek => text()();
  TextColumn get theme => text()();
  TextColumn get location => text()();
  TextColumn get fullDescription => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
