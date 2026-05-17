import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/providers/global_configs.dart';
import '../../mini_apps/my_store/app.dart';
import '../../mini_apps/wallet_tracker/app.dart';
import '../../mini_apps/scheduler/app.dart';
import 'super_app_settings_screen.dart';
import 'ecosystem_dashboard_screen.dart';

import 'super_app_guide_screen.dart';

class LauncherScreen extends ConsumerWidget {
  const LauncherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = Theme.of(context).colorScheme;
    final isAI = ref.watch(isAIConfiguredProvider);
    final isCloud = ref.watch(isCloudConfiguredProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c.primaryContainer, c.surface],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── Header with Settings Gear ──────
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Super App',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1,
                              color: c.primary,
                            ),
                          ),
                          Text(
                            'Select a tool to begin',
                            style: TextStyle(
                              fontSize: 16,
                              color: c.outline,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Help Icon
                    IconButton(
                      icon: Icon(Icons.help_outline_rounded, color: c.outline),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SuperAppGuideScreen()),
                      ),
                    ),
                    // Settings Gear
                    Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SuperAppSettingsScreen()),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.surfaceContainerHighest.withValues(alpha: 0.5),
                          ),
                          child: Icon(Icons.settings_rounded, color: c.primary, size: 26),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // ─── Status Chips ───────────────────
                Row(
                  children: [
                    _StatusIndicator(
                      label: 'AI',
                      isActive: isAI,
                      activeIcon: Icons.check_circle,
                      inactiveIcon: Icons.cancel_outlined,
                      activeColor: Colors.green,
                    ),
                    const SizedBox(width: 8),
                    _StatusIndicator(
                      label: 'Cloud',
                      isActive: isCloud,
                      activeIcon: Icons.cloud_done_rounded,
                      inactiveIcon: Icons.cloud_off_rounded,
                      activeColor: Colors.blue,
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                // ─── Mini-App Grid ──────────────────
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    children: [
                      _LauncherCard(
                        title: 'My Store',
                        subtitle: 'POS & Inventory',
                        icon: Icons.storefront_rounded,
                        color: Colors.blue,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const MyStoreApp()),
                        ),
                      ),
                      _LauncherCard(
                        title: 'GCash & Wallet',
                        subtitle: 'Digital Ledger',
                        icon: Icons.account_balance_wallet_rounded,
                        color: Colors.teal,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const WalletTrackerApp()),
                        ),
                      ),
                      _LauncherCard(
                        title: 'Overview',
                        subtitle: 'Integrated Business Report',
                        icon: Icons.hub_rounded,
                        color: Colors.indigo,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const EcosystemDashboardScreen()),
                        ),
                      ),
                      _LauncherCard(
                        title: 'Scheduler',
                        subtitle: 'Manage Events',
                        icon: Icons.event_note_rounded,
                        color: Colors.orange,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SchedulerApp()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  final String label;
  final bool isActive;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final Color activeColor;

  const _StatusIndicator({
    required this.label,
    required this.isActive,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? activeColor : Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isActive ? activeIcon : inactiveIcon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

class _LauncherCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _LauncherCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(
            color: color.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.outline,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
