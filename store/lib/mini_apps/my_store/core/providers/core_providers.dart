import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ai_service.dart';
import '../database/app_database.dart';
export 'package:my_store/shared/providers/global_configs.dart';
import 'package:my_store/shared/providers/global_configs.dart';

/// Local database instance for My Store
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// AI Service configured with global keys
final aiServiceProvider = Provider<AIService?>((ref) {
  final apiKey = ref.watch(geminiKeyProvider);
  final modelName = ref.watch(geminiModelProvider);
  
  if (apiKey == null || apiKey.isEmpty) return null;
  
  return AIService(
    apiKey: apiKey,
    modelName: modelName,
  );
});
