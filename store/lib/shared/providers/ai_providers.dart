import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/providers/global_configs.dart';
import 'package:my_store/shared/services/ai_service.dart';

/// Provider for the shared AI Service
final aiServiceProvider = Provider<AIService?>((ref) {
  final apiKey = ref.watch(geminiKeyProvider);
  final modelName = ref.watch(geminiModelProvider);

  if (apiKey == null || apiKey.isEmpty) return null;

  return AIService(
    apiKey: apiKey,
    modelName: modelName,
  );
});

/// Status provider for AI connectivity
final aiStatusProvider = FutureProvider<bool>((ref) async {
  final aiService = ref.watch(aiServiceProvider);
  if (aiService == null) return false;
  try {
    return await aiService.testConnection();
  } catch (_) {
    return false;
  }
});
