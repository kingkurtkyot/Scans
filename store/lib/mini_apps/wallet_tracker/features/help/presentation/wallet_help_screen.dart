import 'package:flutter/material.dart';

class WalletHelpScreen extends StatelessWidget {
  const WalletHelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    
    return Scaffold(
      appBar: AppBar(title: const Text('Wallet Tracker Guide')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _HelpTile(
            icon: Icons.account_balance_wallet_rounded,
            title: 'Centralized Asset Management',
            content: 'Wallet accounts (GCash, Maya, Bank) are now managed globally. '
                     'To add or edit your wallets, go to the Super App Settings (Gear icon) on the main launcher. '
                     'Changes there will automatically appear here.',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),
          _HelpTile(
            icon: Icons.notifications_active_rounded,
            title: 'Notification Analyzer',
            content: 'Save time by auto-capturing transactions. The analyzer reads your device notifications '
                     'from GCash, Maya, and Banking apps and creates ledger entries for you automatically.',
            color: Colors.deepOrange,
          ),
          const SizedBox(height: 12),
          _HelpTile(
            icon: Icons.table_chart_rounded,
            title: 'Fee Matrix Rules',
            content: 'Set up rules for common transactions like Cash In or Load. '
                     'Define amount brackets (e.g., ₱1-₱1000) and the system will automatically '
                     'suggest the correct fee when you log a transaction.',
            color: Colors.teal,
          ),
          const SizedBox(height: 12),
          _HelpTile(
            icon: Icons.money_off_rounded,
            title: 'Debt & Utang Tracking',
            content: 'Enable "Debt Tracking" in settings to mark transactions as debts. '
                     'Perfect for keeping track of money owed or borrowed without mixing it with your liquid cash.',
            color: Colors.orange,
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
            ),
            child: const Column(
              children: [
                Text('Pro Tip', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                SizedBox(height: 8),
                Text(
                  'Sales from the "My Store" app also update these balances if you choose a digital wallet at checkout. '
                  'Check the "Ecosystem Overview" on the launcher for the big picture.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  final Color color;

  const _HelpTile({required this.icon, required this.title, required this.content, required this.color});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: c.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 12),
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 12),
            Text(content, style: TextStyle(color: c.onSurface.withValues(alpha: 0.8), height: 1.5)),
          ],
        ),
      ),
    );
  }
}
