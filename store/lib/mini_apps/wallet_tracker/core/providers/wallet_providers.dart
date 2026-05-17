import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/providers/global_configs.dart';
import '../database/wallet_database.dart';
import '../services/wallet_ai_service.dart';
import '../services/notification_analyzer_service.dart';
import '../../features/ledger/data/ledger_repository.dart';

final walletDatabaseProvider = Provider<WalletDatabase>((ref) {
  final db = WalletDatabase();
  ref.onDispose(() => db.close());
  return db;
});

final walletAIServiceProvider = Provider<WalletAIService?>((ref) {
  final apiKey = ref.watch(geminiKeyProvider);
  final model = ref.watch(geminiModelProvider);
  if (apiKey == null || apiKey.isEmpty) return null;
  return WalletAIService(apiKey: apiKey, modelName: model);
});

final notificationAnalyzerProvider = Provider<NotificationAnalyzerService?>((ref) {
  final apiKey = ref.watch(geminiKeyProvider);
  final model = ref.watch(geminiModelProvider);
  if (apiKey == null || apiKey.isEmpty) return null;

  final ledgerRepo = ref.watch(ledgerRepositoryProvider);
  final service = NotificationAnalyzerService(
    apiKey: apiKey,
    modelName: model,
    ledgerRepo: ledgerRepo,
  );
  ref.onDispose(() => service.dispose());
  return service;
});
