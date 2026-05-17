import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/providers/global_configs.dart';
import 'package:my_store/mini_apps/my_store/core/services/supabase_service.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/services/wallet_supabase_service.dart';
import 'package:my_store/mini_apps/scheduler/core/providers/scheduler_providers.dart';

class GlobalSyncService {
  final Ref _ref;

  GlobalSyncService(this._ref);

  /// Checks if auto-sync is enabled in global settings
  bool get isAutoSyncEnabled {
    return _ref.read(sharedPreferencesProvider).getBool('auto_sync_enabled') ?? false;
  }

  /// Pushes all local data to the cloud.
  Future<void> performFullManualSync() async {
    try {
      // 1. Sync My Store
      final storeSync = _ref.read(supabaseServiceProvider);
      await storeSync.syncAllData();

      // 2. Sync Wallet Tracker
      final walletSync = _ref.read(walletSupabaseServiceProvider);
      await walletSync.syncAllData();
      
      // 3. Sync Scheduler
      final schedulerSync = _ref.read(schedulerSupabaseServiceProvider);
      await schedulerSync.syncAllData();

      debugPrint('Full Manual Sync Complete');
    } catch (e) {
      debugPrint('Manual Sync Error: $e');
      rethrow;
    }
  }

  /// Helper to trigger a localized sync if auto-sync is on
  Future<void> triggerAutoSync(Future<void> Function() syncTask) async {
    if (isAutoSyncEnabled) {
      try {
        await syncTask();
      } catch (e) {
        debugPrint('Auto-Sync Background Error: $e');
        // We don't rethrow here to avoid crashing the local UI operation
      }
    }
  }
}

final globalSyncServiceProvider = Provider<GlobalSyncService>((ref) {
  return GlobalSyncService(ref);
});
