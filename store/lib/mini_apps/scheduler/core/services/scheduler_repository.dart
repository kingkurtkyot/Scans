import 'package:drift/drift.dart';
import 'package:my_store/shared/services/activity_logger.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';
import 'package:my_store/mini_apps/scheduler/core/models/schedule_event.dart';

class SchedulerRepository {
  final AppDatabase _db;
  final ActivityLogger _logger;

  SchedulerRepository(this._db, this._logger);

  Future<List<ScheduleEvent>> getAllEvents() async {
    final entities = await _db.select(_db.scheduleEvents).get();
    return entities.map((e) => ScheduleEvent(
      id: e.id,
      date: e.date,
      time: e.time,
      dayOfWeek: e.dayOfWeek,
      theme: e.theme,
      location: e.location,
      fullDescription: e.fullDescription,
    )).toList();
  }

  Future<void> addEvent(ScheduleEvent event) async {
    await _db.into(_db.scheduleEvents).insert(
      ScheduleEventsCompanion.insert(
        id: event.id,
        date: event.date,
        time: event.time,
        dayOfWeek: event.dayOfWeek,
        theme: event.theme,
        location: event.location,
        fullDescription: event.fullDescription,
      ),
    );
    await _logger.logScheduler('created', 'Added event: ${event.theme}', eventId: event.id);
  }

  Future<void> addEvents(List<ScheduleEvent> events) async {
    await _db.batch((b) {
      for (final event in events) {
        b.insert(_db.scheduleEvents, ScheduleEventsCompanion.insert(
          id: event.id,
          date: event.date,
          time: event.time,
          dayOfWeek: event.dayOfWeek,
          theme: event.theme,
          location: event.location,
          fullDescription: event.fullDescription,
        ));
      }
    });
    for (final event in events) {
       await _logger.logScheduler('created', 'Added event: ${event.theme}', eventId: event.id);
    }
  }

  Future<void> deleteEvents(List<String> ids) async {
    await (_db.delete(_db.scheduleEvents)..where((t) => t.id.isIn(ids))).go();
    for (final id in ids) {
      await _logger.logScheduler('deleted', 'Deleted event with ID: $id', eventId: id);
    }
  }

  Future<void> updateEvent(ScheduleEvent event) async {
    await (_db.update(_db.scheduleEvents)..where((t) => t.id.equals(event.id))).write(
      ScheduleEventsCompanion(
        date: Value(event.date),
        time: Value(event.time),
        dayOfWeek: Value(event.dayOfWeek),
        theme: Value(event.theme),
        location: Value(event.location),
        fullDescription: Value(event.fullDescription),
      ),
    );
    await _logger.logScheduler('updated', 'Updated event: ${event.theme}', eventId: event.id);
  }
}
