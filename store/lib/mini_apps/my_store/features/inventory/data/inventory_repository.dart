import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';


import 'package:my_store/mini_apps/my_store/core/services/activity_logger.dart';
import 'package:my_store/shared/services/global_sync_service.dart';
import 'package:my_store/mini_apps/my_store/core/services/supabase_service.dart';

class InventoryRepository {
  final AppDatabase _db;
  final ActivityLogger _logger;
  final Ref _ref;

  InventoryRepository(this._db, this._logger, this._ref);

  void _syncAll() {
    _ref.read(globalSyncServiceProvider).triggerAutoSync(() => 
      _ref.read(supabaseServiceProvider).syncAllData()
    );
  }

  void _syncItems() {
    _ref.read(globalSyncServiceProvider).triggerAutoSync(() => 
      _ref.read(supabaseServiceProvider).syncItems()
    );
  }

  // ─── Categories ───

  Future<List<Category>> getActiveCategories() =>
      (_db.select(_db.categories)..where((c) => c.isArchived.equals(false))..orderBy([(c) => OrderingTerm.asc(c.sortOrder)])).get();

  Stream<List<Category>> watchActiveCategories() =>
      (_db.select(_db.categories)..where((c) => c.isArchived.equals(false))..orderBy([(c) => OrderingTerm.asc(c.sortOrder)])).watch();

  Future<int> insertCategory(CategoriesCompanion category) async {
    final id = await _db.into(_db.categories).insert(category);
    await _logger.logInventory('created', 'New Category: ${category.name.value}');
    _syncAll();
    return id;
  }

  Future<bool> updateCategory(CategoriesCompanion category) async {
    final success = await _db.update(_db.categories).replace(Category(
        id: category.id.value,
        name: category.name.value,
        iconName: category.iconName.value,
        sortOrder: category.sortOrder.value,
        isArchived: category.isArchived.value,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    if (success) {
      await _logger.logInventory('updated', 'Updated Category: ${category.name.value}');
      _syncAll();
    }
    return success;
  }

  Future<void> archiveCategory(int id) async {
    final cat = await (_db.select(_db.categories)..where((c) => c.id.equals(id))).getSingle();
    await (_db.update(_db.categories)..where((c) => c.id.equals(id)))
          .write(CategoriesCompanion(isArchived: const Value(true), updatedAt: Value(DateTime.now())));
    await _logger.logInventory('archived', 'Archived Category: ${cat.name}');
    _syncAll();
  }

  // ─── Items ───

  Future<List<Item>> getActiveItems() =>
      (_db.select(_db.items)..where((i) => i.isArchived.equals(false))..orderBy([(i) => OrderingTerm.asc(i.name)])).get();

  Stream<List<Item>> watchActiveItems() =>
      (_db.select(_db.items)..where((i) => i.isArchived.equals(false))..orderBy([(i) => OrderingTerm.asc(i.name)])).watch();

  Future<List<Item>> getItemsByCategory(int categoryId) =>
      (_db.select(_db.items)..where((i) => i.categoryId.equals(categoryId) & i.isArchived.equals(false))).get();

  Stream<List<Item>> watchItemsByCategory(int categoryId) =>
      (_db.select(_db.items)..where((i) => i.categoryId.equals(categoryId) & i.isArchived.equals(false))).watch();

  Future<Item?> getItemById(int id) =>
      (_db.select(_db.items)..where((i) => i.id.equals(id))).getSingleOrNull();

  Future<int> insertItem(ItemsCompanion item) async {
    final id = await _db.into(_db.items).insert(item);
    await _logger.logInventory('created', 'New Item: ${item.name.value}', itemId: id);
    _syncItems();
    return id;
  }

  Future<void> updateItem(int id, ItemsCompanion item) async {
    await (_db.update(_db.items)..where((i) => i.id.equals(id))).write(item);
    await _logger.logInventory('updated', 'Updated Item: ${item.name.value}', itemId: id);
    _syncItems();
  }

  Future<void> archiveItem(int id) async {
    final item = await getItemById(id);
    await (_db.update(_db.items)..where((i) => i.id.equals(id)))
          .write(ItemsCompanion(isArchived: const Value(true), updatedAt: Value(DateTime.now())));
    if (item != null) await _logger.logInventory('archived', 'Archived Item: ${item.name}', itemId: id);
    _syncItems();
  }

  Future<void> adjustStock(int itemId, int delta) async {
    final item = await getItemById(itemId);
    if (item == null) return;
    final newStock = (item.stock + delta).clamp(0, 999999);
    await (_db.update(_db.items)..where((i) => i.id.equals(itemId)))
        .write(ItemsCompanion(stock: Value(newStock), updatedAt: Value(DateTime.now())));
    await _logger.logInventory('adjustment', 'Manual adjustment for ${item.name}: ${delta > 0 ? '+' : ''}$delta stock', itemId: itemId);
    _syncItems();
  }
}

// ─── Providers ───

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  final db = ref.watch(databaseProvider);
  final logger = ActivityLogger(db);
  return InventoryRepository(db, logger, ref);
});

final categoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(inventoryRepositoryProvider).watchActiveCategories();
});

final allItemsProvider = StreamProvider<List<Item>>((ref) {
  return ref.watch(inventoryRepositoryProvider).watchActiveItems();
});

final selectedCategoryProvider = StateProvider<int?>((ref) => null);

final filteredItemsProvider = StreamProvider<List<Item>>((ref) {
  final repo = ref.watch(inventoryRepositoryProvider);
  final categoryId = ref.watch(selectedCategoryProvider);
  if (categoryId == null) {
    return repo.watchActiveItems();
  }
  return repo.watchItemsByCategory(categoryId);
});
