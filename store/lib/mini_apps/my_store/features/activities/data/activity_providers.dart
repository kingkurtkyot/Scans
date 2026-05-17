import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/mini_apps/my_store/core/services/activity_logger.dart';

/// Provider for the centralized activity logger
final activityLoggerProvider = Provider<ActivityLogger>((ref) {
  return ActivityLogger(ref.watch(databaseProvider));
});
