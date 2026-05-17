import 'package:flutter/material.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Guide')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _HelpCard(icon: Icons.store, title: 'Welcome to My Store', content: 'My Store is your offline-first Point of Sale and Inventory Management app. Everything works without internet — you only need Wi-Fi for AI features and cloud backups.'),
        const SizedBox(height: 12),
        _HelpCard(icon: Icons.point_of_sale, title: 'Making a Sale', content: '1. Go to the POS tab\n2. Tap items to add them to your cart\n3. Tap Checkout to review\n4. Select a payment method\n5. Confirm — receipt is generated automatically!'),
        const SizedBox(height: 12),
        _HelpCard(icon: Icons.inventory_2, title: 'Managing Inventory', content: '1. Go to Inventory tab\n2. Add categories first (tap the + icon in the app bar)\n3. Add items with the floating + button\n4. Set reorder levels to get low-stock alerts\n5. Toggle "Bottle Deposit" for bottled items'),
        const SizedBox(height: 12),
        _HelpCard(icon: Icons.credit_card_off, title: 'Utang (Credit) System', content: '1. Create a Customer first (Credits tab → People icon)\n2. At checkout, select "Utang" as payment\n3. Choose the customer\n4. Track and record partial payments in the Credits tab\n5. Progress bar shows how much has been paid'),
        const SizedBox(height: 12),
        _HelpCard(icon: Icons.smart_toy, title: 'AI Features (Online)', content: 'Requires internet & a Gemini API key:\n\n• Smart Item Entry — photograph a product, AI fills in name, price, and category\n• Smart Restocking — photograph a receipt, AI updates stock levels\n\nSet up in Settings → AI Configuration'),
        const SizedBox(height: 12),
        _HelpCard(icon: Icons.dashboard, title: 'Dashboard & Ecosystem', content: 'Your financial command center shows Cash on Hand, Inventory Value, and Digital Wallets. These assets are centralized — a sale here updates your global balances shared with the Wallet Tracker app.'),
        const SizedBox(height: 12),
        _HelpCard(icon: Icons.pie_chart_rounded, title: 'Ecosystem Overview', content: 'Check the "Venn Diagram" report on the main launcher to see how your store inventory and personal digital assets combine into your total business wealth.'),
        const SizedBox(height: 12),
        _HelpCard(icon: Icons.cloud_sync, title: 'Super App Settings', content: 'Configure AI keys, Supabase credentials, and manage Global Wallet Accounts in the launcher gear icon. These settings are shared across all your mini-apps.'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: context.colors.primaryContainer.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.auto_graph, color: context.colors.primary),
              const SizedBox(width: 8),
              Text('The Living Roadmap', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: context.colors.primary)),
            ]),
            const SizedBox(height: 12),
            _buildRoadmapItem(Icons.cloud_done, 'Supabase Cloud (ACTIVE)', 'Real-time synchronization and secure off-site backups are fully operational.'),
            _buildRoadmapItem(Icons.group, 'Employee Management (UPCOMING)', 'Role-based access control (Admin vs. Cashier) and shift-tracking reports.'),
            _buildRoadmapItem(Icons.shopping_bag, 'E-Commerce Bridge (UPCOMING)', 'Generate a web storefront catalog from your local inventory with one tap.'),
            _buildRoadmapItem(Icons.notifications_active, 'Smart Notifications', 'Low-stock and expiry push notifications coming in V1.1.'),
          ]),
        ),
        const SizedBox(height: 16),
        _HelpCard(
          icon: Icons.psychology_alt, 
          title: 'App Scope & AI Limits', 
          content: '• The app is designed for high-speed offline operations.\n'
                   '• AI Vision works best with clear, well-lit photos of single products.\n'
                   '• Cloud Sync is autonomous; it triggers automatically after every transaction.'
        ),
      ]),
    );
  }

  Widget _buildRoadmapItem(IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: Colors.blue.shade700),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          Text(desc, style: const TextStyle(fontSize: 12, height: 1.3)),
        ])),
      ]),
    );
  }
}

class _HelpCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  const _HelpCard({required this.icon, required this.title, required this.content});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: c.surfaceContainerLow, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: c.primary), const SizedBox(width: 10),
          Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: c.onSurface)),
        ]),
        const SizedBox(height: 10),
        Text(content, style: TextStyle(color: c.onSurface.withValues(alpha: 0.8), height: 1.5)),
      ]),
    );
  }
}
