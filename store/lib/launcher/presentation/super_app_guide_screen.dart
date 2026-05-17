import 'package:flutter/material.dart';

class SuperAppGuideScreen extends StatelessWidget {
  const SuperAppGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ecosystem Guide')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _GuideHeader(
            title: 'Unified Business Intelligence',
            subtitle: 'Learn how your My Store and Wallet Tracker apps work together as one cohesive ecosystem.',
          ),
          const SizedBox(height: 24),
          
          _GuideSection(
            title: 'The Super App Settings',
            icon: Icons.settings_suggest_rounded,
            color: Colors.blue,
            content: 'The "Gear" icon on the launcher is the brain of your ecosystem. Use it to:\n'
                     '• Set global Gemini AI keys (shared by all apps)\n'
                     '• Configure Supabase Cloud backups\n'
                     '• Manage Asset Accounts (GCash, Maya, Cash) in one place',
          ),
          const SizedBox(height: 16),
          
          _GuideSection(
            title: 'Centralized Asset Management',
            icon: Icons.account_balance_rounded,
            color: Colors.teal,
            content: 'Instead of managing wallets per app, we use Global Wallets. '
                     'Adding a wallet in the Super App Settings makes it available for both store sales and personal ledger entries. '
                     'This ensures your "Total Wealth" is always accurate.',
          ),
          const SizedBox(height: 16),
          
          _GuideSection(
            title: 'The Ecosystem Overview',
            icon: Icons.pie_chart_rounded,
            color: Colors.indigo,
            content: 'The "Venn Diagram" report shows the intersection of your business. '
                     'Inventory value from your store is combined with your digital wallet balances '
                     'to give you a "Total Business Wealth" report.',
          ),
          const SizedBox(height: 16),
          
          _GuideSection(
            title: 'How the Apps Sync',
            icon: Icons.sync_rounded,
            color: Colors.orange,
            content: '• My Store: Sales automatically adjust the balance of your chosen global wallet (e.g., a GCash sale adds money to your Global GCash balance).\n'
                     '• Wallet Tracker: Use this for personal expenses, cash-ins/outs, and detailed fee tracking without affecting store inventory.',
          ),
          const SizedBox(height: 16),
          
          _GuideSection(
            title: 'Unified Audit Trail & Mini-App Trackers',
            icon: Icons.history_edu_rounded,
            color: Colors.deepPurple,
            content: 'Every action you take—from selling an item to updating a wallet—is recorded in the global Ecosystem Audit Trail. '
                     'In addition to the global view, each mini-app (My Store, Wallet Tracker, Scheduler) now features its own dedicated Activity Log. '
                     'This allows you to view tool-specific history without clutter from other apps, while the Super App maintain the complete "Big Picture" audit history.',
          ),
          const SizedBox(height: 16),
          
          _GuideSection(
            title: 'Intelligent Scheduler',
            icon: Icons.auto_awesome_rounded,
            color: Colors.pink,
            content: 'The Scheduler app uses your shared Gemini AI key to intelligently parse event details from images and text. '
                     'Events are automatically categorized into "Due Today", "Tomorrow", and "Upcoming" to help you prioritize your time. '
                     'Every scheduling action is logged in the unified activity tracker, and you can export any group of events (Today, Tomorrow, or History groups) '
                     'as premium PNG images by clicking the "Share" icon in the timeframe headers.',
          ),
          const SizedBox(height: 32),
          
          Center(
            child: Text(
              'v2.0.0 · Centralized Ecosystem',
              style: TextStyle(color: Theme.of(context).colorScheme.outline, fontSize: 12),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _GuideHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const _GuideHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(subtitle, style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.outline)),
      ],
    );
  }
}

class _GuideSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final String content;

  const _GuideSection({
    required this.title,
    required this.icon,
    required this.color,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 16),
          Text(content, style: TextStyle(color: c.onSurface.withValues(alpha: 0.8), height: 1.5, fontSize: 14)),
        ],
      ),
    );
  }
}
