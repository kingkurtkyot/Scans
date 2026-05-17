import 'package:flutter/material.dart';
import 'package:my_store/shared/widgets/mini_app_activity_screen.dart';
import '../../pos/presentation/receipt_screen.dart';
import '../../inventory/presentation/item_form_screen.dart';
import '../../inventory/data/inventory_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';

class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MiniAppActivityScreen(
      title: 'My Store Activity',
      modules: const ['inventory', 'pos', 'credits', 'settings', 'cash_flow'],
      deepLinkHandler: (context, log) {
        if (log.referenceId == null || log.referenceType == null) return const SizedBox.shrink();
        
        switch (log.referenceType) {
          case 'transactions':
            Navigator.push(context, MaterialPageRoute(builder: (_) => ReceiptScreen(transactionId: log.referenceId!)));
            break;
          case 'items':
            _navigateToItem(context, ref, log.referenceId!);
            break;
          default:
            context.showSnack('Details: ${log.description}');
        }
        return const SizedBox.shrink();
      },
    );
  }

  Future<void> _navigateToItem(BuildContext context, WidgetRef ref, int itemId) async {
    final item = await ref.read(inventoryRepositoryProvider).getItemById(itemId);
    if (item != null && context.mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => ItemFormScreen(item: item)));
    }
  }
}
