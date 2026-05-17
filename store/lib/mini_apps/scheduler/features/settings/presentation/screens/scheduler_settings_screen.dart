import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_store/shared/providers/global_configs.dart';
import 'package:my_store/shared/providers/ai_providers.dart';
import 'package:my_store/mini_apps/scheduler/core/providers/scheduler_providers.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';

class SchedulerSettingsScreen extends ConsumerWidget {
  const SchedulerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiStatus = ref.watch(aiStatusProvider);
    final geminiModel = ref.watch(geminiModelProvider);
    final prefs = ref.watch(sharedPreferencesProvider);

    final notifMins = prefs.getInt('scheduler_notif_minutes') ?? 30;
    final defaultLoc = prefs.getString('scheduler_default_location') ?? 'Not Set';
    final autoArchive = prefs.getBool('scheduler_auto_archive') ?? true;

    return Scaffold(
      appBar: AppBar(
        title: Text('Scheduler Settings', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader('Intelligence Service'),
          aiStatus.when(
            data: (isConnected) => Card(
              elevation: 0,
              color: isConnected ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: isConnected ? Colors.green.withValues(alpha: 0.3) : Colors.red.withValues(alpha: 0.3)),
              ),
              child: ListTile(
                leading: Icon(
                  isConnected ? Icons.auto_awesome : Icons.auto_awesome_outlined,
                  color: isConnected ? Colors.green : Colors.red,
                ),
                title: Text(
                  'Gemini AI Status',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  isConnected ? 'Connected (Model: $geminiModel)' : 'Connection Failed - Check API Key',
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
                trailing: isConnected 
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: () => ref.invalidate(aiStatusProvider),
                    ),
              ),
            ),
            loading: () => const Card(child: ListTile(title: Text('Checking AI Status...'), trailing: CircularProgressIndicator())),
            error: (e, s) => Card(child: ListTile(title: Text('AI Error: $e'), trailing: const Icon(Icons.error, color: Colors.red))),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('Preferences'),
          _buildSettingTile(
            context,
            icon: Icons.notifications_active_outlined,
            title: 'Default Notification',
            subtitle: '$notifMins minutes before event',
            onTap: () => _showIntDialog(context, ref, 'scheduler_notif_minutes', 'Notif Minutes', notifMins),
          ),
          _buildSettingTile(
            context,
            icon: Icons.location_on_outlined,
            title: 'Default Location',
            subtitle: defaultLoc,
            onTap: () => _showTextDialog(context, ref, 'scheduler_default_location', 'Default Location', defaultLoc),
          ),
          _buildSettingTile(
            context,
            icon: Icons.sync_rounded,
            title: 'Auto-Archive',
            subtitle: 'Archive events after 24 hours',
            trailing: Switch(
              value: autoArchive, 
              onChanged: (v) => prefs.setBool('scheduler_auto_archive', v),
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('Data Management'),
          _buildSettingTile(
            context,
            icon: Icons.table_chart_outlined,
            title: 'Export to Excel',
            subtitle: 'Generate spreadsheet of all events',
            onTap: () async {
              final events = ref.read(schedulerProvider).value ?? [];
              if (events.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No events to export')));
                return;
              }
              final columns = ['Date', 'Time', 'Day', 'Theme', 'Location', 'Description'];
              final rows = events.map((e) => [e.date, e.time, e.dayOfWeek, e.theme, e.location, e.fullDescription]).toList();
              await ref.read(exportServiceProvider).exportToExcel(
                fileName: 'Schedule_Export_${DateTime.now().millisecondsSinceEpoch}',
                columns: columns,
                rows: rows,
              );
            },
          ),
          ListTile(
            title: Text(
              'Clear All Events',
              style: GoogleFonts.poppins(color: Colors.red, fontWeight: FontWeight.w600),
            ),
            leading: const Icon(Icons.delete_forever_outlined, color: Colors.red),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Clear All Events?'),
                  content: const Text('This will permanently delete every event in your scheduler. This action cannot be undone.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () => Navigator.pop(ctx, true), 
                      child: const Text('Clear All')
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                final events = ref.read(schedulerProvider).value ?? [];
                await ref.read(schedulerProvider.notifier).deleteEvents(events.map((e) => e.id).toList());
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Scheduler cleared')));
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Colors.grey,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildSettingTile(BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant, width: 1),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(subtitle, style: GoogleFonts.poppins(fontSize: 12)),
        trailing: trailing ?? const Icon(Icons.chevron_right_rounded),
      ),
    );
  }

  void _showIntDialog(BuildContext context, WidgetRef ref, String key, String label, int current) {
    final controller = TextEditingController(text: current.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit $label'),
        content: TextField(controller: controller, keyboardType: TextInputType.number),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final val = int.tryParse(controller.text) ?? current;
              ref.read(sharedPreferencesProvider).setInt(key, val);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showTextDialog(BuildContext context, WidgetRef ref, String key, String label, String current) {
    final controller = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit $label'),
        content: TextField(controller: controller),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(sharedPreferencesProvider).setString(key, controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
