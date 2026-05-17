import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';

class SettingsRepository {
  final AppDatabase _db;
  SettingsRepository(this._db);

  Future<String?> getValue(String key) async {
    final row = await (_db.select(_db.storeSettings)..where((s) => s.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setValue(String key, String value) async {
    final existing = await (_db.select(_db.storeSettings)..where((s) => s.key.equals(key))).getSingleOrNull();
    if (existing != null) {
      await (_db.update(_db.storeSettings)..where((s) => s.key.equals(key))).write(StoreSettingsCompanion(value: Value(value)));
    } else {
      await _db.into(_db.storeSettings).insert(StoreSettingsCompanion.insert(key: key, value: value));
    }
  }

  Future<Map<String, String>> getAllSettings() async {
    final rows = await _db.select(_db.storeSettings).get();
    return {for (final r in rows) r.key: r.value};
  }

  Stream<String?> watchSetting(String key) {
    return (_db.select(_db.storeSettings)..where((s) => s.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.value);
  }
}

final storeSettingProvider = StreamProvider.family<String?, String>((ref, key) {
  return ref.watch(settingsRepositoryProvider).watchSetting(key);
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) => SettingsRepository(ref.watch(databaseProvider)));
