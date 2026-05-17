import 'package:drift/drift.dart';
import '../../mini_apps/my_store/core/database/app_database.dart';

/// Centralized audit logger that records every system action
class ActivityLogger {
  final AppDatabase _db;

  ActivityLogger(this._db);

  /// Log an action to the activity_logs table
  Future<void> log({
    required String module,
    required String action,
    required String description,
    int? referenceId,
    String? referenceStringId,
    String? referenceType,
  }) async {
    await _db
        .into(_db.activityLogs)
        .insert(
          ActivityLogsCompanion.insert(
            module: module,
            action: action,
            description: description,
            referenceId: Value(referenceId),
            referenceStringId: Value(referenceStringId),
            referenceType: Value(referenceType),
          ),
        );
  }

  // ─── Convenience methods ───

  Future<void> logInventory(String action, String desc, {int? itemId}) => log(
    module: 'inventory',
    action: action,
    description: desc,
    referenceId: itemId,
    referenceType: itemId != null ? 'items' : null,
  );

  Future<void> logPOS(String action, String desc, {int? transactionId}) => log(
    module: 'pos',
    action: action,
    description: desc,
    referenceId: transactionId,
    referenceType: transactionId != null ? 'transactions' : null,
  );

  Future<void> logCredits(String action, String desc, {int? creditId}) => log(
    module: 'credits',
    action: action,
    description: desc,
    referenceId: creditId,
    referenceType: creditId != null ? 'credit_entries' : null,
  );

  Future<void> logSettings(String action, String desc) =>
      log(module: 'settings', action: action, description: desc);

  Future<void> logCashFlow(String action, String desc, {int? walletId}) => log(
    module: 'cash_flow',
    action: action,
    description: desc,
    referenceId: walletId,
    referenceType: walletId != null ? 'wallet_accounts' : null,
  );

  Future<void> logWallet(
    String action,
    String desc, {
    int? entryId,
    int? accountId,
  }) => log(
    module: 'wallet',
    action: action,
    description: desc,
    referenceId: entryId ?? accountId,
    referenceType:
        entryId != null
            ? 'wallet_ledger'
            : (accountId != null ? 'wallet_accounts' : null),
  );

  Future<void> logSuperApp(String action, String desc) =>
      log(module: 'super_app', action: action, description: desc);

  Future<void> logScheduler(String action, String desc, {String? eventId}) =>
      log(
        module: 'scheduler',
        action: action,
        description: desc,
        referenceStringId: eventId,
        referenceType: eventId != null ? 'schedule_events' : null,
      );
}
