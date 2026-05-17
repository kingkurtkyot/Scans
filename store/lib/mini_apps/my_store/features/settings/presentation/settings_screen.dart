import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import '../data/settings_repository.dart';
import '../../activities/data/activity_providers.dart';

import '../../help/presentation/help_screen.dart';
import '../../activities/presentation/activity_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAI = ref.watch(isAIConfiguredProvider);
    final isCloud = ref.watch(isCloudConfiguredProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _SettingsSection(title: 'Appearance', children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('Choose your signature color:', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ),
          SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Colors.blue, Colors.teal, Colors.green, Colors.orange, Colors.red, Colors.purple, Colors.pink, Colors.brown
              ].map((color) {
                final isSelected = ref.watch(primaryColorProvider) == color;
                return GestureDetector(
                  onTap: () async {
                    ref.read(primaryColorProvider.notifier).state = color;
                    await ref.read(sharedPreferencesProvider).setInt('primary_color', color.toARGB32());
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                      boxShadow: isSelected ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8, spreadRadius: 2)] : null,
                    ),
                    child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
        ]),
        _SettingsSection(title: 'Business', children: [
          _SettingsTile(icon: Icons.store, title: 'Store Name', subtitle: 'My Store', onTap: () => _editSetting(context, ref, 'store_name', 'Store Name')),
        ]),
        const SizedBox(height: 16),

        _SettingsSection(title: 'Hardware & Printers', children: [
          _ReactiveSettingsTile(icon: Icons.print, title: 'Auto-Print Receipt', keyStr: 'auto_print_receipt', defaultVal: 'false', onTap: () => _editSetting(context, ref, 'auto_print_receipt', 'Auto-Print Receipt')),
          _ReactiveSettingsTile(icon: Icons.title, title: 'Receipt Header', keyStr: 'receipt_header', defaultVal: 'My Store', onTap: () => _editSetting(context, ref, 'receipt_header', 'Receipt Header')),
          _ReactiveSettingsTile(icon: Icons.text_snippet, title: 'Receipt Footer', keyStr: 'receipt_footer', defaultVal: 'Thank you!', onTap: () => _editSetting(context, ref, 'receipt_footer', 'Receipt Footer')),
        ]),
        const SizedBox(height: 16),

        _SettingsSection(title: 'Inventory & Sales', children: [
          _ReactiveSettingsTile(icon: Icons.percent, title: 'Tax Rate (%)', keyStr: 'tax_rate', defaultVal: '0', onTap: () => _editSetting(context, ref, 'tax_rate', 'Tax Rate (%)', isNumber: true)),
          _ReactiveSettingsTile(icon: Icons.warning_amber_rounded, title: 'Low Stock Threshold', keyStr: 'low_stock_threshold', defaultVal: '5', onTap: () => _editSetting(context, ref, 'low_stock_threshold', 'Low Stock Threshold', isNumber: true)),
        ]),
        const SizedBox(height: 16),

        // ─── Centralized Config Status (Read-Only) ──────
        _SettingsSection(title: 'AI & Cloud', children: [
          _StatusTile(
            icon: Icons.smart_toy_rounded,
            title: 'AI (Gemini)',
            isActive: isAI,
            activeText: 'Connected',
            inactiveText: 'Not Configured',
          ),
          _StatusTile(
            icon: Icons.cloud_rounded,
            title: 'Cloud (Supabase)',
            isActive: isCloud,
            activeText: 'Connected',
            inactiveText: 'Not Configured',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              'Configure AI & Cloud in Super App Settings (launcher gear icon)',
              style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.outline, fontStyle: FontStyle.italic),
            ),
          ),
        ]),
        const SizedBox(height: 16),


        _SettingsSection(title: 'App', children: [
          _SettingsTile(icon: Icons.history, title: 'Activity Log', subtitle: 'View all system actions', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ActivityScreen()))),
          _SettingsTile(icon: Icons.help_outline, title: 'Help & Guide', subtitle: 'How to use My Store', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpScreen()))),
          _SettingsTile(icon: Icons.info_outline, title: 'About', subtitle: 'My Store v1.0.0', onTap: () => _showAbout(context)),
        ]),
        const SizedBox(height: 24),
        _SettingsSection(title: 'Danger Zone', children: [
          _SettingsTile(
            icon: Icons.delete_forever, 
            title: 'Wipe All Data', 
            subtitle: 'Reset everything to zero', 
            onTap: () => _confirmWipe(context, ref),
          ),
        ]),
        const SizedBox(height: 40),
      ]),
    );
  }

  Future<void> _confirmWipe(BuildContext context, WidgetRef ref) async {
    final ctrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('WIPE ALL DATA?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('This will delete everything: inventory, sales, customers, and financial records. YOUR STORE WILL BE RESET TO ZERO.'),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              decoration: const InputDecoration(labelText: 'Type "DELETE" to confirm', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: ctrl,
            builder: (context, value, child) => FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: value.text == 'DELETE' ? () => Navigator.pop(ctx, true) : null, 
              child: const Text('YES, WIPE EVERYTHING'),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final db = ref.read(databaseProvider);
      // Simple wipe: delete from all tables
      await db.transaction(() async {
        for (final table in db.allTables) {
          await db.delete(table).go();
        }
      });
      if (context.mounted) {
        context.showSnack('Store has been reset successfully.');
        Navigator.pop(context); // Close settings
      }
    }
  }

  void _editSetting(BuildContext context, WidgetRef ref, String key, String label, {bool isNumber = false}) async {
    final currentVal = await ref.read(settingsRepositoryProvider).getValue(key);
    final ctrl = TextEditingController(text: currentVal ?? '');
    
    if (context.mounted) {
      showDialog(context: context, builder: (ctx) => AlertDialog(
        title: Text('Edit $label'),
        content: TextField(
          controller: ctrl, 
          decoration: InputDecoration(labelText: label), 
          keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
          autofocus: true
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            if (ctrl.text.trim().isEmpty) return;
            await ref.read(settingsRepositoryProvider).setValue(key, ctrl.text.trim());
            await ref.read(activityLoggerProvider).logSettings('updated', 'Updated $label to: ${ctrl.text.trim()}');
            if (ctx.mounted) Navigator.pop(ctx);
          }, child: const Text('Save')),
        ],
      ));
    }
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(context: context, applicationName: 'My Store', applicationVersion: '1.0.0', applicationLegalese: 'Offline-first POS & Inventory Management', applicationIcon: const Icon(Icons.store, size: 48));
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SettingsSection({required this.title, required this.children});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: c.primary, fontSize: 13)),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(color: c.surfaceContainerLow, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5))),
        child: Column(children: children),
      ),
    ]);
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _SettingsTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return ListTile(leading: Icon(icon), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text(subtitle), trailing: const Icon(Icons.chevron_right), onTap: onTap, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)));
  }
}

class _ReactiveSettingsTile extends ConsumerWidget {
  final IconData icon;
  final String title;
  final String keyStr;
  final String defaultVal;
  final VoidCallback onTap;
  
  const _ReactiveSettingsTile({required this.icon, required this.title, required this.keyStr, required this.defaultVal, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final valAsync = ref.watch(storeSettingProvider(keyStr));
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(valAsync.value ?? defaultVal),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
    );
  }
}

class _StatusTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isActive;
  final String activeText;
  final String inactiveText;
  const _StatusTile({required this.icon, required this.title, required this.isActive, required this.activeText, required this.inactiveText});
  @override
  Widget build(BuildContext context) {
    final color = isActive ? Colors.green : Colors.orange;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          isActive ? activeText : inactiveText,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
