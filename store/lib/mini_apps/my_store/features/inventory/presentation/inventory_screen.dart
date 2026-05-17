import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import 'package:my_store/shared/extensions/num_extensions.dart';
import '../data/inventory_repository.dart';
import '../../activities/data/activity_providers.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'item_form_screen.dart';
import 'smart_restock_screen.dart';
import 'price_increase_poster_screen.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:my_store/shared/extensions/date_extensions.dart';

/// Inventory screen with category tabs and item grid
class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final selectedCat = ref.watch(selectedCategoryProvider);
    final items = ref.watch(filteredItemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long, color: Colors.teal),
            tooltip: 'Smart Restock (AI Scan)',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SmartRestockScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.psychology_outlined),
            tooltip: 'AI Restock Advice',
            onPressed: () => _showAIRestockAdvice(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Add Category',
            onPressed: () => _showAddCategoryDialog(context, ref),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'poster') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const PriceIncreasePosterScreen()));
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'poster',
                child: Row(
                  children: [
                    Icon(Icons.picture_as_pdf, size: 18),
                    SizedBox(width: 8),
                    Text('Price Increase Poster'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // ─── Category Filter Bar ───
          categories.when(
            data: (cats) => SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('All'),
                      selected: selectedCat == null,
                      onSelected: (_) => ref.read(selectedCategoryProvider.notifier).state = null,
                    ),
                  ),
                  ...cats.map((cat) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(cat.name),
                          selected: selectedCat == cat.id,
                          onSelected: (_) =>
                              ref.read(selectedCategoryProvider.notifier).state =
                                  selectedCat == cat.id ? null : cat.id,
                          onDeleted: () => _showEditCategoryDialog(context, ref, cat),
                          deleteIcon: const Icon(Icons.edit, size: 14),
                        ),
                      )),
                ],
              ),
            ),
            loading: () => const SizedBox(height: 48),
            error: (_, __) => const SizedBox(height: 48),
          ),
          const SizedBox(height: 8),

          // ─── Items Grid ───
          Expanded(
            child: items.when(
              data: (itemList) {
                if (itemList.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome, size: 64, color: context.colors.primary.withValues(alpha: 0.5)),
                          const SizedBox(height: 24),
                          Text('Welcome to Your Masterpiece', style: context.textStyles.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          const Text(
                            'Step 1: Add a Category (top right ⊕ icon)\n'
                            'Step 2: Add your first Product (+ button below)\n'
                            'Step 3: Try "Smart AI Entry" for auto-fill!',
                            textAlign: TextAlign.center,
                            style: TextStyle(height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // If a specific category is selected, show a single grid
                if (selectedCat != null) {
                  return _buildItemGrid(context, itemList);
                }

                // If "All" is selected, group by category
                return categories.when(
                  data: (cats) {
                    final grouped = <int, List<Item>>{};
                    for (final item in itemList) {
                      grouped.putIfAbsent(item.categoryId, () => []).add(item);
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: cats.length,
                      itemBuilder: (context, index) {
                        final cat = cats[index];
                        final catItems = grouped[cat.id] ?? [];
                        if (catItems.isEmpty) return const SizedBox.shrink();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                              child: Row(
                                children: [
                                  Icon(Icons.category_outlined, size: 18, color: context.colors.primary),
                                  const SizedBox(width: 8),
                                  Text(
                                    cat.name.toUpperCase(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                      letterSpacing: 1.2,
                                      color: context.colors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _buildItemGrid(context, catItems, shrinkWrap: true),
                          ],
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ItemFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }

  Widget _buildItemGrid(BuildContext context, List<Item> itemList, {bool shrinkWrap = false}) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: itemList.length,
      itemBuilder: (context, index) => _ItemCard(item: itemList[index]),
    );
  }

  Future<void> _showAIRestockAdvice(BuildContext context, WidgetRef ref) async {
    final aiService = ref.read(aiServiceProvider);
    if (aiService == null) {
      context.showSnack('AI setup required. Add Gemini API Key in Settings.', isError: true);
      return;
    }

    // Get low stock items
    final allItems = await ref.read(allItemsProvider.future);
    final lowStockItems = allItems.where((i) => i.stock <= i.reorderLevel).map((i) => '${i.name} (${i.stock} ${i.unit} left)').toList();

    if (lowStockItems.isEmpty) {
      if (context.mounted) context.showSnack('All items are well-stocked!');
      return;
    }

    final storeName = ref.read(sharedPreferencesProvider).getString('store_name') ?? 'My Store';

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(children: [
            Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            const Text('AI Restock Advice'),
          ]),
          content: FutureBuilder<String>(
            future: aiService.getRestockAdvice(storeName, lowStockItems),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Consulting Gemini AI...'),
                  ],
                );
              }
              if (snapshot.hasError) return Text('Error: ${snapshot.error}');
              return SingleChildScrollView(child: Text(snapshot.data ?? 'No advice.'));
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ],
        ),
      );
    }
  }

  void _showAddCategoryDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Category'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Category name'),
          textCapitalization: TextCapitalization.words,
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              final repo = ref.read(inventoryRepositoryProvider);
              final logger = ref.read(activityLoggerProvider);
              await repo.insertCategory(
                CategoriesCompanion.insert(name: controller.text.trim()),
              );
              await logger.logInventory('created', 'Created category: ${controller.text.trim()}');
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showEditCategoryDialog(BuildContext context, WidgetRef ref, Category category) {
    final controller = TextEditingController(text: category.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit ${category.name}'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Category name'),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Archive Category?'),
                  content: const Text('Items in this category will still exist but the category will be hidden.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Archive')),
                  ],
                ),
              );
              if (confirmed == true && context.mounted) {
                await ref.read(inventoryRepositoryProvider).archiveCategory(category.id);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            }, 
            child: const Text('Archive', style: TextStyle(color: Colors.red)),
          ),
          const Spacer(),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              await ref.read(inventoryRepositoryProvider).updateCategory(
                category.toCompanion(false).copyWith(name: Value(controller.text.trim())),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

// ─── Item Card Widget ───
class _ItemCard extends StatelessWidget {
  final Item item;

  const _ItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLowStock = item.stock <= item.reorderLevel;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ItemFormScreen(item: item)),
      ),
      onLongPress: () => _showItemHistory(context, item),
      child: Container(
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isLowStock ? Colors.orange.withValues(alpha: 0.6) : c.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image or icon
              Expanded(
                child: Center(
                  child: item.imagePath != null && item.imagePath!.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(item.imagePath!),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(Icons.image, size: 48, color: c.outline),
                          ),
                        )
                      : Icon(Icons.inventory_2, size: 48, color: c.outline),
                ),
              ),
              const SizedBox(height: 8),
              // Name
              Text(
                item.name,
                style: TextStyle(fontWeight: FontWeight.w600, color: c.onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              // Price
              Text(
                item.sellingPrice.toPeso(),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.greenAccent : Colors.green.shade700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              // Stock badge
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: isLowStock
                          ? Colors.orange.withValues(alpha: 0.15)
                          : Colors.green.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${item.stock} ${item.unit}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isLowStock ? Colors.orange.shade700 : Colors.green.shade700,
                      ),
                    ),
                  ),
                  if (item.hasBottleDeposit) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.local_drink, size: 14, color: c.primary),
                  ],
                  const Spacer(),
                  // History Icon
                  Consumer(builder: (context, ref, _) {
                    return InkWell(
                      onTap: () => _showItemHistory(context, item),
                      child: Icon(Icons.history, size: 18, color: c.outline),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showItemHistory(BuildContext context, Item item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _ItemHistorySheet(item: item),
    );
  }
}

class _ItemHistorySheet extends ConsumerWidget {
  final Item item;
  const _ItemHistorySheet({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final logsFuture = (db.select(db.activityLogs)
          ..where((l) => l.referenceId.equals(item.id) & l.referenceType.equals('items'))
          ..orderBy([(a) => OrderingTerm.desc(a.timestamp)]))
        .get();

    return Container(
      padding: const EdgeInsets.all(24),
      height: MediaQuery.of(context).size.height * 0.6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('History: ${item.name}', style: context.textStyles.titleLarge),
              const Spacer(),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          const Divider(),
          Expanded(
            child: FutureBuilder<List<ActivityLog>>(
              future: logsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                final logs = snapshot.data ?? [];
                if (logs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.history_toggle_off, size: 48, color: context.colors.outline),
                        const SizedBox(height: 16),
                        const Text('No adjustments recorded yet'),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (ctx, i) {
                    final log = logs[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(_iconForAction(log.action), color: _colorForAction(log.action)),
                      title: Text(log.description),
                      subtitle: Text(log.timestamp.toRelative()),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForAction(String action) {
    switch (action) {
      case 'created': return Icons.add_circle_outline;
      case 'updated': return Icons.edit_note;
      case 'adjustment': return Icons.tune;
      case 'archived': return Icons.archive_outlined;
      default: return Icons.info_outline;
    }
  }

  Color _colorForAction(String action) {
    switch (action) {
      case 'created': return Colors.green;
      case 'updated': return Colors.blue;
      case 'adjustment': return Colors.orange;
      case 'archived': return Colors.red;
      default: return Colors.grey;
    }
  }
}
