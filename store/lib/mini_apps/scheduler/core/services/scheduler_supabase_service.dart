import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';

class SchedulerSupabaseService {
  final AppDatabase _db;
  final SupabaseClient? _client;

  SchedulerSupabaseService(this._db, this._client);

  Future<void> syncAllData() async {
    if (_client == null) return;

    final events = await _db.select(_db.scheduleEvents).get();
    if (events.isEmpty) return;

    final data = events.map((e) => {
      'id': e.id,
      'date': e.date,
      'time': e.time,
      'dayOfWeek': e.dayOfWeek,
      'theme': e.theme,
      'location': e.location,
      'fullDescription': e.fullDescription,
    }).toList();

    await _client.from('schedule_events').upsert(data);
  }
}
