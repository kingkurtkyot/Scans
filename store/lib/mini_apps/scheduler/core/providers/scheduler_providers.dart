import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/shared/services/activity_logger.dart';
import 'package:my_store/mini_apps/scheduler/core/services/scheduler_repository.dart';
import 'package:my_store/mini_apps/scheduler/core/services/scheduler_supabase_service.dart';
import 'package:my_store/mini_apps/scheduler/core/models/schedule_event.dart';

/// Activity Logger provider
final activityLoggerProvider = Provider<ActivityLogger>((ref) {
  final db = ref.watch(databaseProvider);
  return ActivityLogger(db);
});

/// Scheduler Repository provider
final schedulerRepositoryProvider = Provider<SchedulerRepository>((ref) {
  final db = ref.watch(databaseProvider);
  final logger = ref.watch(activityLoggerProvider);
  return SchedulerRepository(db, logger);
});

/// State notifier for schedule events
class SchedulerNotifier extends StateNotifier<AsyncValue<List<ScheduleEvent>>> {
  final SchedulerRepository _repository;

  SchedulerNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadEvents();
  }

  Future<void> loadEvents() async {
    state = const AsyncValue.loading();
    try {
      final events = await _repository.getAllEvents();
      state = AsyncValue.data(events);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addEvent(ScheduleEvent event) async {
    await _repository.addEvent(event);
    await loadEvents();
  }

  Future<void> addEvents(List<ScheduleEvent> events) async {
    await _repository.addEvents(events);
    await loadEvents();
  }

  Future<void> deleteEvents(List<String> ids) async {
    await _repository.deleteEvents(ids);
    await loadEvents();
  }

  Future<void> updateEvent(ScheduleEvent event) async {
    await _repository.updateEvent(event);
    await loadEvents();
  }
}

/// Provider for the scheduler state
final schedulerProvider = StateNotifierProvider<SchedulerNotifier, AsyncValue<List<ScheduleEvent>>>((ref) {
  final repository = ref.watch(schedulerRepositoryProvider);
  return SchedulerNotifier(repository);
});

final schedulerSupabaseServiceProvider = Provider<SchedulerSupabaseService>((ref) {
  final db = ref.watch(databaseProvider);
  final client = ref.watch(supabaseClientProvider);
  return SchedulerSupabaseService(db, client);
});
