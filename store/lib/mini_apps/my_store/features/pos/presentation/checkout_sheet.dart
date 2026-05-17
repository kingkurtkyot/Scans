import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import 'package:my_store/shared/extensions/num_extensions.dart';
import '../data/pos_repository.dart';
import '../../customers/data/customer_repository.dart';
import 'package:my_store/mini_apps/my_store/core/services/rate_limiter.dart';
import 'receipt_screen.dart';

class CheckoutState {
  final int? paymentMethodId;
  final int? customerId;
  final String amountReceived;
  final bool processing;
  CheckoutState({this.paymentMethodId, this.customerId, this.amountReceived = '', this.processing = false});
  CheckoutState copyWith({int? paymentMethodId, int? customerId, String? amountReceived, bool? processing}) {
    return CheckoutState(
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      customerId: customerId ?? this.customerId,
      amountReceived: amountReceived ?? this.amountReceived,
      processing: processing ?? this.processing,
    );
  }
}

class CheckoutNotifier extends StateNotifier<CheckoutState> {
  CheckoutNotifier() : super(CheckoutState());
  void setPaymentMethod(int? id) => state = state.copyWith(paymentMethodId: id);
  void setCustomer(int? id) => state = state.copyWith(customerId: id);
  void setAmountReceived(String amount) => state = state.copyWith(amountReceived: amount);
  void setProcessing(bool p) => state = state.copyWith(processing: p);
}

final checkoutProvider = StateNotifierProvider.autoDispose<CheckoutNotifier, CheckoutState>((ref) {
  return CheckoutNotifier();
});

class CheckoutSheet extends ConsumerWidget {
  const CheckoutSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final paymentMethods = ref.watch(paymentMethodsProvider);
    final customers = ref.watch(customersListProvider);
    final checkoutState = ref.watch(checkoutProvider);
    final checkoutNotifier = ref.read(checkoutProvider.notifier);
    final c = context.colors;

    final total = cartNotifier.totalAmount;
    final paid = double.tryParse(checkoutState.amountReceived) ?? 0.0;
    final change = paid - total;

    final isUtang = paymentMethods.whenOrNull(data: (methods) {
      if (checkoutState.paymentMethodId == null) return false;
      return methods.where((m) => m.id == checkoutState.paymentMethodId).firstOrNull?.name.toLowerCase() == 'utang';
    }) ?? false;

    return DraggableScrollableSheet(
      initialChildSize: 0.9, maxChildSize: 0.95, minChildSize: 0.6,
      builder: (context, scrollCtrl) => Container(
        decoration: BoxDecoration(color: c.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(children: [
          Container(width: 40, height: 4, margin: const EdgeInsets.only(top: 12), decoration: BoxDecoration(color: c.outlineVariant, borderRadius: BorderRadius.circular(2))),
          Padding(padding: const EdgeInsets.all(16), child: Row(children: [
            Text('Checkout', style: context.textStyles.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const Spacer(),
            TextButton.icon(onPressed: () { cartNotifier.clear(); Navigator.pop(context); }, icon: const Icon(Icons.delete_outline), label: const Text('Clear Cart')),
          ])),
          
          Expanded(child: ListView(
            controller: scrollCtrl,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              // ─── Item List ───
              ...cart.map((ci) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(backgroundColor: c.primaryContainer, child: Icon(ci.item.hasBottleDeposit ? Icons.local_drink : Icons.inventory_2, color: c.onPrimaryContainer, size: 20)),
                title: Text(ci.item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text('${ci.item.sellingPrice.toPeso()} x ${ci.quantity}', style: TextStyle(fontSize: 12, color: c.outline)),
                trailing: Text(ci.lineTotal.toPeso(), style: const TextStyle(fontWeight: FontWeight.bold)),
              )),
              
              const Divider(height: 32),
              
              // ─── Payment Method ───
              paymentMethods.when(
                data: (methods) => DropdownButtonFormField<int>(
                  initialValue: checkoutState.paymentMethodId,
                  decoration: const InputDecoration(labelText: 'Select Payment Method', prefixIcon: Icon(Icons.payments_outlined)),
                  items: methods.map((m) => DropdownMenuItem(value: m.id, child: Text(m.name))).toList(),
                  onChanged: checkoutNotifier.setPaymentMethod,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const Text('Error loading methods'),
              ),
              
              const SizedBox(height: 16),

              // ─── Amount Input (The "Industrial" fix) ───
              if (!isUtang) ...[
                TextField(
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Cash Received (₱)',
                    prefixIcon: const Icon(Icons.money),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.check_circle_outline),
                      tooltip: 'Exact Amount',
                      onPressed: () => checkoutNotifier.setAmountReceived(total.toStringAsFixed(2)),
                    ),
                  ),
                  onChanged: checkoutNotifier.setAmountReceived,
                  controller: TextEditingController.fromValue(TextEditingValue(
                    text: checkoutState.amountReceived,
                    selection: TextSelection.collapsed(offset: checkoutState.amountReceived.length),
                  )),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [50, 100, 500, 1000].map((val) => ActionChip(
                    label: Text('₱$val'),
                    onPressed: () {
                      final current = double.tryParse(checkoutState.amountReceived) ?? 0.0;
                      checkoutNotifier.setAmountReceived((current + val).toStringAsFixed(2));
                    },
                  )).toList(),
                ),
                if (paid > 0) Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    change >= 0 ? 'Change: ${change.toPeso()}' : 'Short: ${(total - paid).toPeso()}',
                    style: TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.bold, 
                      color: change >= 0 ? Colors.green : Colors.red
                    ),
                  ),
                ),
              ],

              // ─── Utang / Customer Section ───
              if (isUtang) ...[
                Row(
                  children: [
                    Expanded(
                      child: customers.when(
                        data: (custs) => DropdownButtonFormField<int>(
                          initialValue: checkoutState.customerId,
                          decoration: const InputDecoration(labelText: 'Select Customer', prefixIcon: Icon(Icons.person_outline)),
                          items: custs.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                          onChanged: checkoutNotifier.setCustomer,
                        ),
                        loading: () => const LinearProgressIndicator(),
                        error: (_, __) => const Text('Error'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      icon: const Icon(Icons.person_add_alt_1),
                      onPressed: () => _showAddCustomerQuick(context, ref),
                      tooltip: 'Add New Customer',
                    ),
                  ],
                ),
              ],
              
              const SizedBox(height: 32),
            ],
          )),

          // ─── Footer Action ───
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: c.surfaceContainerHigh,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Grand Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      Text(total.toPeso(), style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: c.primary)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: (checkoutState.processing || 
                                 checkoutState.paymentMethodId == null || 
                                 (!isUtang && paid < total) || 
                                 (isUtang && checkoutState.customerId == null)) 
                          ? null 
                          : () => _processPayment(context, ref, checkoutState.paymentMethodId!, checkoutState.customerId, paid),
                      icon: checkoutState.processing 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.check_circle),
                      label: Text(checkoutState.processing ? 'RECORDING...' : 'CONFIRM SALE', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }

  void _showAddCustomerQuick(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Customer'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Full Name', hintText: 'Enter name...'),
          autofocus: true,
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              final repo = ref.read(customerRepositoryProvider);
              final id = await repo.insertCustomer(CustomersCompanion.insert(name: controller.text.trim()));
              ref.read(checkoutProvider.notifier).setCustomer(id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Add & Select'),
          ),
        ],
      ),
    );
  }

  Future<void> _processPayment(BuildContext context, WidgetRef ref, int paymentMethodId, int? customerId, double amountPaid) async {
    await ActionRateLimiter.preventDoubleTap('checkout', () async {
      final checkoutN = ref.read(checkoutProvider.notifier);
      final totalAmount = ref.read(cartProvider.notifier).totalAmount;
      checkoutN.setProcessing(true);
      try {
        final posRepo = ref.read(posRepositoryProvider);
        final cart = ref.read(cartProvider);
        final methods = await ref.read(paymentMethodsProvider.future);
        final method = methods.firstWhere((m) => m.id == paymentMethodId);
        final isUtang = method.name.toLowerCase() == 'utang';

        int txnId;
        if (isUtang) {
          txnId = await posRepo.processCreditSale(cart: cart, customerId: customerId!);
        } else {
          txnId = await posRepo.processSale(cart: cart, paymentMethodId: paymentMethodId);
        }

        await HapticFeedback.heavyImpact();
        ref.read(cartProvider.notifier).clear();
        
        if (context.mounted) {
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(builder: (_) => ReceiptScreen(
            transactionId: txnId,
            paidAmount: amountPaid,
            change: amountPaid - totalAmount,
          )));
        }
      } catch (e) {
        if (context.mounted) context.showSnack('Payment failed: $e', isError: true);
      } finally {
        checkoutN.setProcessing(false);
      }
    });
  }
}
