import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import 'package:my_store/shared/extensions/num_extensions.dart';
import '../../inventory/data/inventory_repository.dart';
import '../data/pos_repository.dart';
import 'package:my_store/mini_apps/my_store/core/services/barcode_service.dart';
import 'checkout_sheet.dart';

/// POS screen — product grid with category tabs and floating cart
class POSScreen extends ConsumerWidget {
  const POSScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final selectedCat = ref.watch(selectedCategoryProvider);
    final items = ref.watch(filteredItemsProvider);
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Point of Sale'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Scan Barcode',
            onPressed: () => _handleBarcodeScan(context, ref),
          ),
          if (cart.isNotEmpty)
            Badge(
              label: Text('${cartNotifier.itemCount}'),
              child: IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => _openCheckout(context),
              ),
            )
          else
            const IconButton(
              icon: Icon(Icons.shopping_cart_outlined),
              onPressed: null,
            ),
        ],
      ),
      body: Column(
        children: [
          // ─── Category Filter ───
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
                              ref.read(selectedCategoryProvider.notifier).state = selectedCat == cat.id ? null : cat.id,
                        ),
                      )),
                ],
              ),
            ),
            loading: () => const SizedBox(height: 48),
            error: (_, __) => const SizedBox(height: 48),
          ),

          // ─── Product Grid ───
          Expanded(
            child: items.when(
              data: (itemList) {
                if (itemList.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.storefront_outlined, size: 64, color: context.colors.outline),
                        const SizedBox(height: 16),
                        Text('No products available', style: context.textStyles.titleMedium),
                        const SizedBox(height: 8),
                        Text('Add items in the Inventory tab first', style: TextStyle(color: context.colors.outline)),
                      ],
                    ),
                  );
                }

                // If a specific category is selected, show a single grid
                if (selectedCat != null) {
                  return _buildItemGrid(context, ref, itemList, cart, cartNotifier);
                }

                // If "All" is selected, group by category
                return categories.when(
                  data: (cats) {
                    final grouped = <int, List<dynamic>>{};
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
                                  Icon(Icons.label_important_outline, size: 18, color: context.colors.primary),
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
                            _buildItemGrid(context, ref, catItems, cart, cartNotifier, shrinkWrap: true),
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

      // ─── Cart Summary Bar ───
      bottomNavigationBar: cart.isNotEmpty
          ? _CartSummaryBar(
              total: cartNotifier.totalAmount,
              itemCount: cartNotifier.itemCount,
              deposits: cartNotifier.totalDeposits,
              onCheckout: () => _openCheckout(context),
            )
          : null,
    );
  }

  Widget _buildItemGrid(BuildContext context, WidgetRef ref, List<dynamic> itemList, List<dynamic> cart, dynamic cartNotifier, {bool shrinkWrap = false}) {
    return LayoutBuilder(builder: (context, constraints) {
      final cols = (constraints.maxWidth / 120).floor().clamp(2, 6);
      return GridView.builder(
        padding: const EdgeInsets.all(12),
        shrinkWrap: shrinkWrap,
        physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          childAspectRatio: 0.75,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: itemList.length,
        itemBuilder: (context, index) {
          final item = itemList[index];
          final inCart = cart.any((ci) => ci.item.id == item.id);
          final cartQty = inCart ? cart.firstWhere((ci) => ci.item.id == item.id).quantity : 0;

          return _POSItemCard(
            item: item,
            inCart: inCart,
            cartQty: cartQty,
            onTap: () {
              if (item.stock <= 0) {
                context.showSnack('${item.name} is out of stock!', isError: true);
                return;
              }
              cartNotifier.addItem(item);
            },
          );
        },
      );
    });
  }

  void _openCheckout(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const CheckoutSheet(),
    );
  }

  Future<void> _handleBarcodeScan(BuildContext context, WidgetRef ref) async {
    final code = await BarcodeService.scan(context);
    if (code == null) return;

    final allItems = await ref.read(allItemsProvider.future);
    final item = allItems.where((i) => i.barcode == code).firstOrNull;

    if (item != null) {
      if (item.stock <= 0) {
        if (context.mounted) context.showSnack('${item.name} is out of stock!', isError: true);
      } else {
        ref.read(cartProvider.notifier).addItem(item);
        if (context.mounted) context.showSnack('Added ${item.name} to cart');
      }
    } else {
      if (context.mounted) context.showSnack('No item found with barcode: $code', isError: true);
    }
  }
}

// ─── POS Item Card ───
class _POSItemCard extends StatelessWidget {
  final dynamic item;
  final bool inCart;
  final int cartQty;
  final VoidCallback onTap;

  const _POSItemCard({
    required this.item,
    required this.inCart,
    required this.cartQty,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outOfStock = item.stock <= 0;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: inCart
              ? c.primaryContainer.withValues(alpha: 0.3)
              : c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: inCart ? c.primary : c.outlineVariant.withValues(alpha: 0.4),
            width: inCart ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: item.imagePath != null && item.imagePath!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(item.imagePath!),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                item.hasBottleDeposit ? Icons.local_drink : Icons.inventory_2,
                                size: 32,
                                color: outOfStock ? c.outline : c.primary,
                              ),
                            ),
                          )
                        : Icon(
                            item.hasBottleDeposit ? Icons.local_drink : Icons.inventory_2,
                            size: 32,
                            color: outOfStock ? c.outline : c.primary,
                          ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: outOfStock ? c.outline : c.onSurface,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.sellingPrice.toPeso(),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.greenAccent : Colors.green.shade700,
                    ),
                  ),
                  if (outOfStock)
                    Text('OUT OF STOCK', style: TextStyle(fontSize: 9, color: Colors.red.shade600, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            // Cart quantity badge
            if (inCart)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: c.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$cartQty',
                    style: TextStyle(color: c.onPrimary, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Cart Summary Bar ───
class _CartSummaryBar extends StatelessWidget {
  final double total;
  final int itemCount;
  final double deposits;
  final VoidCallback onCheckout;

  const _CartSummaryBar({
    required this.total,
    required this.itemCount,
    required this.deposits,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.primaryContainer,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    total.toPeso(),
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: c.onPrimaryContainer),
                  ),
                  Text(
                    '$itemCount item${itemCount > 1 ? 's' : ''}${deposits > 0 ? ' · ${deposits.toPeso()} deposit' : ''}',
                    style: TextStyle(fontSize: 12, color: c.onPrimaryContainer.withValues(alpha: 0.7)),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: onCheckout,
              icon: const Icon(Icons.shopping_cart_checkout),
              label: const Text('Checkout'),
            ),
          ],
        ),
      ),
    );
  }
}
