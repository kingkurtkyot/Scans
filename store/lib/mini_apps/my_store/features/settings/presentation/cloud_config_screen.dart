import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:my_store/mini_apps/my_store/core/services/supabase_service.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import '../data/settings_repository.dart';
import '../../activities/data/activity_providers.dart';

class CloudConfigScreen extends ConsumerStatefulWidget {
  const CloudConfigScreen({super.key});

  @override
  ConsumerState<CloudConfigScreen> createState() => _CloudConfigScreenState();
}

class _CloudConfigScreenState extends ConsumerState<CloudConfigScreen> {
  final _urlCtrl = TextEditingController();
  final _keyCtrl = TextEditingController();
  bool _testing = false;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final repo = ref.read(settingsRepositoryProvider);
    _urlCtrl.text = await repo.getValue('supabase_url') ?? 'https://gktmumvzgxkvjdeomeka.supabase.co';
    _keyCtrl.text = await repo.getValue('supabase_key') ?? 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdrdG11bXZ6Z3hrdmpkZW9tZWthIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg1MTI5OTQsImV4cCI6MjA5NDA4ODk5NH0.TfOu--paDZmXKK5lde5h2x8_b52Jb-ddBP7TW6U5T0c';
  }

  Future<void> _testConnection() async {
    setState(() => _testing = true);
    try {
      // Temporary client for testing
      final client = SupabaseClient(_urlCtrl.text.trim(), _keyCtrl.text.trim());
      await client.from('items').select().limit(1); // Try to select anything
      if (mounted) context.showSnack('Connection Successful! ✅');
    } catch (e) {
      if (mounted) context.showSnack('Connection Failed: ${e.toString()}', isError: true);
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _save() async {
    final repo = ref.read(settingsRepositoryProvider);
    final logger = ref.read(activityLoggerProvider);
    final url = _urlCtrl.text.trim();
    final key = _keyCtrl.text.trim();

    await repo.setValue('supabase_url', url);
    await repo.setValue('supabase_key', key);
    
    // Sync global providers
    ref.read(supabaseUrlProvider.notifier).state = url;
    ref.read(supabaseKeyProvider.notifier).state = key;

    await logger.logSettings('updated', 'Updated Supabase Cloud configuration');
    
    if (mounted) {
      context.showSnack('Cloud configuration updated! Live sync ready. ✅');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cloud Sync Config')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.colors.primaryContainer.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.cloud_done, color: context.colors.primary),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    'Supabase provides secure, real-time cloud backups and multi-device sync for your store.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _urlCtrl,
            decoration: const InputDecoration(
              labelText: 'Supabase URL',
              prefixIcon: Icon(Icons.link),
              hintText: 'https://xyz.supabase.co',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _keyCtrl,
            decoration: const InputDecoration(
              labelText: 'Anon Key',
              prefixIcon: Icon(Icons.vpn_key),
            ),
            obscureText: true,
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: _testing ? null : _testConnection,
            icon: _testing 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
              : const Icon(Icons.cable),
            label: const Text('Test Connection'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('Save Configuration'),
          ),
          const Divider(height: 48),
          const _SectionHeader(title: 'Cloud Tools', icon: Icons.auto_awesome),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _testing ? null : _syncAll,
            icon: const Icon(Icons.sync),
            label: const Text('Sync All Data to Cloud'),
            style: FilledButton.styleFrom(backgroundColor: Colors.teal.shade700),
          ),
          const SizedBox(height: 8),
          const Text(
            'This will upload all local transactions and inventory to your Supabase instance.',
            style: TextStyle(fontSize: 11, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _syncAll() async {
    setState(() => _testing = true);
    try {
      await ref.read(supabaseServiceProvider).syncAllData();
      if (mounted) context.showSnack('Sync Complete! 🚀');
    } catch (e) {
      if (mounted) context.showSnack('Sync Failed: ${e.toString()}', isError: true);
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: context.colors.primary),
        const SizedBox(width: 8),
        Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: context.colors.primary)),
      ],
    );
  }
}
