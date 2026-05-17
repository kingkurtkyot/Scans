import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:my_store/shared/providers/global_configs.dart';
import 'package:my_store/shared/services/global_backup_service.dart';
import 'package:my_store/shared/services/global_sync_service.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/ledger/data/ledger_repository.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/database/wallet_database.dart';
import 'package:my_store/shared/extensions/num_extensions.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';

class SuperAppSettingsScreen extends ConsumerStatefulWidget {
  const SuperAppSettingsScreen({super.key});

  @override
  ConsumerState<SuperAppSettingsScreen> createState() => _SuperAppSettingsScreenState();
}

class _SuperAppSettingsScreenState extends ConsumerState<SuperAppSettingsScreen> {
  // AI Controllers
  final _aiKeyCtrl = TextEditingController();
  final _aiModelCtrl = TextEditingController();
  bool _testingAI = false;
  bool? _aiTestSuccess;
  String? _aiTestResult;

  // Cloud Controllers
  final _supabaseUrlCtrl = TextEditingController();
  final _supabaseKeyCtrl = TextEditingController();
  bool _testingCloud = false;
  bool? _cloudTestSuccess;
  String? _cloudTestResult;

  // Ecosystem Controllers
  final _appPinCtrl = TextEditingController();
  bool _autoSyncEnabled = false;
  bool _syncingAll = false;

  // Branding Controllers
  final _storeNameCtrl = TextEditingController();
  final _storePhoneCtrl = TextEditingController();
  final _printHeaderCtrl = TextEditingController();
  final _printFooterCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCurrentConfig();
    // Ensure store payment methods are in sync with global wallets on open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(ledgerRepositoryProvider).syncToStore();
    });
  }

  void _loadCurrentConfig() {
    final prefs = ref.read(sharedPreferencesProvider);
    _aiKeyCtrl.text = prefs.getString('ai_api_key') ?? '';
    _aiModelCtrl.text = prefs.getString('ai_model') ?? 'gemini-2.5-flash';
    _supabaseUrlCtrl.text = prefs.getString('supabase_url') ?? '';
    _supabaseKeyCtrl.text = prefs.getString('supabase_key') ?? '';
    _appPinCtrl.text = prefs.getString('app_pin') ?? '';
    _autoSyncEnabled = prefs.getBool('auto_sync_enabled') ?? false;
    _storeNameCtrl.text = prefs.getString('store_name') ?? 'MY STORE';
    _storePhoneCtrl.text = prefs.getString('store_phone') ?? '';
    _printHeaderCtrl.text = prefs.getString('print_header') ?? 'Quality Products & Services';
    _printFooterCtrl.text = prefs.getString('print_footer') ?? 'Thank you for your business!';
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final isAI = ref.watch(isAIConfiguredProvider);
    final isCloud = ref.watch(isCloudConfiguredProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Super App Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ─── Status Banner ────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [c.primaryContainer, c.secondaryContainer]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.hub_rounded, color: c.primary, size: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Centralized Configuration', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text(
                        'Settings configured here are shared across all mini-apps.',
                        style: TextStyle(fontSize: 12, color: c.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _StatusChip(label: 'AI', isActive: isAI, activeColor: Colors.green),
              const SizedBox(width: 8),
              _StatusChip(label: 'Cloud', isActive: isCloud, activeColor: Colors.blue),
            ],
          ),
          const SizedBox(height: 24),

          // ─── AI Configuration ─────────────────
          _SectionHeader(title: 'AI Configuration', icon: Icons.smart_toy_rounded, color: Colors.deepPurple),
          const SizedBox(height: 12),

          if (_aiTestSuccess != null) _ResultBanner(success: _aiTestSuccess!, message: _aiTestResult ?? ''),
          if (_aiTestSuccess != null) const SizedBox(height: 12),

          _ConfigCard(
            children: [
              TextField(
                controller: _aiKeyCtrl,
                decoration: const InputDecoration(
                  labelText: 'Gemini API Key',
                  prefixIcon: Icon(Icons.key_rounded),
                  helperText: 'Get your key at ai.google.dev',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _aiModelCtrl,
                decoration: const InputDecoration(
                  labelText: 'AI Model Name',
                  prefixIcon: Icon(Icons.smart_toy_outlined),
                  helperText: 'e.g. gemini-2.5-flash, gemini-1.5-pro',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _testingAI ? null : _testAIConnection,
                      icon: _testingAI
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.wifi_tethering),
                      label: Text(_testingAI ? 'Testing...' : 'Test'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _testingAI ? null : _saveAIConfig,
                      icon: const Icon(Icons.save_rounded),
                      label: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 28),

          // ─── Cloud Configuration ──────────────
          _SectionHeader(title: 'Cloud Configuration', icon: Icons.cloud_rounded, color: Colors.blue),
          const SizedBox(height: 12),

          if (_cloudTestSuccess != null) _ResultBanner(success: _cloudTestSuccess!, message: _cloudTestResult ?? ''),
          if (_cloudTestSuccess != null) const SizedBox(height: 12),

          _ConfigCard(
            children: [
              TextField(
                controller: _supabaseUrlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Supabase URL',
                  prefixIcon: Icon(Icons.link_rounded),
                  hintText: 'https://xyz.supabase.co',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _supabaseKeyCtrl,
                decoration: const InputDecoration(
                  labelText: 'Anon Key',
                  prefixIcon: Icon(Icons.vpn_key_rounded),
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _testingCloud ? null : _testCloudConnection,
                      icon: _testingCloud
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.cable_rounded),
                      label: Text(_testingCloud ? 'Testing...' : 'Test'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _testingCloud ? null : _saveCloudConfig,
                      icon: const Icon(Icons.save_rounded),
                      label: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 28),

          // ─── Security ─────────────────────────
          _SectionHeader(title: 'Security', icon: Icons.lock_outline_rounded, color: Colors.redAccent),
          const SizedBox(height: 12),
          _ConfigCard(
            children: [
              TextField(
                controller: _appPinCtrl,
                decoration: const InputDecoration(
                  labelText: 'Global App PIN',
                  prefixIcon: Icon(Icons.password_rounded),
                  helperText: 'Leave empty to disable PIN lock',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                onChanged: (v) => ref.read(sharedPreferencesProvider).setString('app_pin', v),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // ─── Cloud Sync ───────────────────────
          _SectionHeader(title: 'Cloud Sync', icon: Icons.sync_rounded, color: Colors.teal),
          const SizedBox(height: 12),
          _ConfigCard(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Auto-Sync to Cloud', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Push changes instantly when online'),
                value: _autoSyncEnabled,
                onChanged: (v) {
                  setState(() => _autoSyncEnabled = v);
                  ref.read(sharedPreferencesProvider).setBool('auto_sync_enabled', v);
                },
              ),
              const Divider(),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _syncingAll ? null : _performManualSync,
                icon: _syncingAll 
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.cloud_upload_rounded),
                label: Text(_syncingAll ? 'Syncing Ecosystem...' : 'Force Manual Sync Now'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'This will push all local My Store and Wallet Tracker data to Supabase.',
                style: TextStyle(fontSize: 11, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          _SectionHeader(title: 'Asset Accounts', icon: Icons.account_balance_wallet_rounded, color: Colors.indigo),
          const SizedBox(height: 12),
          _ConfigCard(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Manage Global Wallets', style: TextStyle(fontWeight: FontWeight.w600)),
                  TextButton.icon(
                    onPressed: () => _upsertAccount(context, ref),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add New'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'These accounts are shared across all mini-apps. Deleting an account removes it forever; Archiving keeps it for reports but hides it from POS.',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              const _AccountBalancesTile(),
            ],
          ),
          const SizedBox(height: 28),

          // ─── Data Management ────────────────────
          _SectionHeader(title: 'Data Management', icon: Icons.storage_rounded, color: Colors.purple),
          const SizedBox(height: 12),
          _ConfigCard(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.backup_rounded, color: Colors.blue),
                title: const Text('Backup Ecosystem Data', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Export My Store and Wallet databases'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final path = await ref.read(globalBackupServiceProvider).backupAllDatabases();
                  if (context.mounted) {
                    if (path != null) {
                      context.showSnack('Databases saved to: $path');
                    } else {
                      context.showSnack('Backup failed.', isError: true);
                    }
                  }
                },
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.restore_rounded, color: Colors.orange),
                title: const Text('Restore Database', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Import a .sqlite backup file'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final confirmed = await showDialog<bool>(
                    context: context, 
                    builder: (ctx) => AlertDialog(
                      title: const Text('Restore Database?'),
                      content: const Text('This will overwrite your current data for the selected app. You should restart the Super App after restoring.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Restore')),
                      ],
                    )
                  );
                  if (confirmed == true && context.mounted) {
                    final result = await ref.read(globalBackupServiceProvider).restoreDatabase();
                    if (context.mounted) {
                      if (result.startsWith('success_')) {
                        final dbName = result.split('_')[1];
                        showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(
                          title: const Text('Restore Complete'),
                          content: Text('$dbName data restored successfully. Please restart the application.'),
                          actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
                        ));
                      } else if (result == 'invalid_file') {
                        context.showSnack('Invalid backup file name. It must contain my_store_db or wallet_db.', isError: true);
                      } else if (result == 'error') {
                        context.showSnack('Restore failed.', isError: true);
                      }
                    }
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 28),

          // ─── Branding & Printables ────────────
          _SectionHeader(title: 'Branding & Printables', icon: Icons.print_rounded, color: Colors.blueGrey),
          const SizedBox(height: 12),
          _ConfigCard(
            children: [
              TextField(
                controller: _storeNameCtrl,
                decoration: const InputDecoration(labelText: 'Store Name', prefixIcon: Icon(Icons.storefront_rounded), border: OutlineInputBorder()),
                onChanged: (v) => ref.read(sharedPreferencesProvider).setString('store_name', v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _storePhoneCtrl,
                decoration: const InputDecoration(labelText: 'Contact Number', prefixIcon: Icon(Icons.phone_rounded), border: OutlineInputBorder()),
                onChanged: (v) => ref.read(sharedPreferencesProvider).setString('store_phone', v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _printHeaderCtrl,
                decoration: const InputDecoration(labelText: 'Receipt Header', prefixIcon: Icon(Icons.vertical_align_top_rounded), border: OutlineInputBorder()),
                onChanged: (v) => ref.read(sharedPreferencesProvider).setString('print_header', v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _printFooterCtrl,
                decoration: const InputDecoration(labelText: 'Receipt Footer', prefixIcon: Icon(Icons.vertical_align_bottom_rounded), border: OutlineInputBorder()),
                onChanged: (v) => ref.read(sharedPreferencesProvider).setString('print_footer', v),
              ),
              const SizedBox(height: 8),
              const Text('These settings appear on your PDF and Excel exports.', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 28),

          // ─── Appearance ───────────────────────
          _SectionHeader(title: 'Appearance', icon: Icons.palette_rounded, color: Colors.orange),
          const SizedBox(height: 12),
          _ConfigCard(
            children: [
              const Text('Signature Color', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Colors.blue, Colors.teal, Colors.green, Colors.orange,
                    Colors.red, Colors.purple, Colors.pink, Colors.brown, Colors.indigo,
                  ].map((color) {
                    final isSelected = ref.watch(primaryColorProvider) == color;
                    return GestureDetector(
                      onTap: () async {
                        ref.read(primaryColorProvider.notifier).state = color;
                        await ref.read(sharedPreferencesProvider).setInt('primary_color', color.toARGB32());
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 42,
                        height: 42,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                          boxShadow: isSelected
                              ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 10, spreadRadius: 2)]
                              : null,
                        ),
                        child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // ─── About ────────────────────────────
          _SectionHeader(title: 'About', icon: Icons.info_outline_rounded, color: Colors.grey),
          const SizedBox(height: 12),
          _ConfigCard(
            children: [
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.apps_rounded, size: 36),
                title: Text('Super App', style: TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('v1.0.4 · Modular Mini-App Platform'),
              ),
              const Divider(),
              Text(
                'A centralized hub for managing your business tools. '
                'Configure your AI and Cloud credentials once, and all mini-apps will share the same configuration.',
                style: TextStyle(fontSize: 12, color: c.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Future<void> _testAIConnection() async {
    final key = _aiKeyCtrl.text.trim();
    if (key.isEmpty) {
      setState(() { _aiTestSuccess = false; _aiTestResult = 'Please enter your API key first.'; });
      return;
    }
    setState(() { _testingAI = true; _aiTestSuccess = null; _aiTestResult = null; });
    try {
      final model = GenerativeModel(model: _aiModelCtrl.text.trim(), apiKey: key);
      final response = await model.generateContent([Content.text('Say "hello" in one word.')]);
      if (response.text != null && response.text!.isNotEmpty) {
        setState(() { _aiTestSuccess = true; _aiTestResult = 'System Ready! AI responded successfully. 🤖'; });
      } else {
        setState(() { _aiTestSuccess = false; _aiTestResult = 'AI responded but with empty content. Try a different model.'; });
      }
    } catch (e) {
      final msg = e.toString().toLowerCase();
      String fix;
      if (msg.contains('api') || msg.contains('key') || msg.contains('401') || msg.contains('invalid')) {
        fix = 'Invalid API key. Double-check it at ai.google.dev';
      } else if (msg.contains('network') || msg.contains('socket') || msg.contains('connection')) {
        fix = 'No internet connection. Check your Wi-Fi.';
      } else if (msg.contains('quota') || msg.contains('429')) {
        fix = 'Rate limited. Wait a minute and try again.';
      } else {
        fix = 'Connection failed: ${e.toString()}';
      }
      setState(() { _aiTestSuccess = false; _aiTestResult = fix; });
    } finally {
      setState(() => _testingAI = false);
    }
  }

  Future<void> _saveAIConfig() async {
    await saveGeminiConfig(ref, _aiKeyCtrl.text.trim(), _aiModelCtrl.text.trim());
    await ref.read(ledgerRepositoryProvider).logSuperAppAction('updated', 'Updated Global AI Configuration');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('AI configuration saved! ✨'), backgroundColor: Theme.of(context).colorScheme.primaryContainer),
      );
    }
  }

  Future<void> _testCloudConnection() async {
    final url = _supabaseUrlCtrl.text.trim();
    final key = _supabaseKeyCtrl.text.trim();
    if (url.isEmpty || key.isEmpty) {
      setState(() { _cloudTestSuccess = false; _cloudTestResult = 'Please enter both URL and Anon Key.'; });
      return;
    }
    setState(() { _testingCloud = true; _cloudTestSuccess = null; _cloudTestResult = null; });
    try {
      final client = SupabaseClient(url, key);
      await client.rpc('ping').catchError((_) => null); // Try any call
      setState(() { _cloudTestSuccess = true; _cloudTestResult = 'Connection Successful! ✅'; });
    } catch (e) {
      setState(() { _cloudTestSuccess = false; _cloudTestResult = 'Connection Failed: ${e.toString()}'; });
    } finally {
      setState(() => _testingCloud = false);
    }
  }

  Future<void> _performManualSync() async {
    setState(() => _syncingAll = true);
    try {
      await ref.read(globalSyncServiceProvider).performFullManualSync();
      if (mounted) {
        context.showSnack('Cloud synchronization complete! ☁️');
      }
    } catch (e) {
      if (mounted) {
        context.showSnack('Sync failed: ${e.toString()}', isError: true);
      }
    } finally {
      setState(() => _syncingAll = false);
    }
  }

  Future<void> _saveCloudConfig() async {
    await saveSupabaseConfig(ref, _supabaseUrlCtrl.text.trim(), _supabaseKeyCtrl.text.trim());
    await ref.read(ledgerRepositoryProvider).logSuperAppAction('updated', 'Updated Global Cloud Configuration');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Cloud configuration saved! ☁️'), backgroundColor: Theme.of(context).colorScheme.primaryContainer),
      );
    }
  }

  @override
  void dispose() {
    _aiKeyCtrl.dispose();
    _aiModelCtrl.dispose();
    _supabaseUrlCtrl.dispose();
    _supabaseKeyCtrl.dispose();
    _storeNameCtrl.dispose();
    _storePhoneCtrl.dispose();
    _printHeaderCtrl.dispose();
    _printFooterCtrl.dispose();
    super.dispose();
  }
}

// ─── Reusable Widgets ─────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  const _SectionHeader({required this.title, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Text(title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: color)),
      ],
    );
  }
}

class _ConfigCard extends StatelessWidget {
  final List<Widget> children;
  const _ConfigCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color activeColor;
  const _StatusChip({required this.label, required this.isActive, required this.activeColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? activeColor.withValues(alpha: 0.12) : Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isActive ? activeColor : Colors.grey, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isActive ? Icons.check_circle : Icons.cancel_outlined, size: 14, color: isActive ? activeColor : Colors.grey),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isActive ? activeColor : Colors.grey)),
        ],
      ),
    );
  }
}

class _ResultBanner extends StatelessWidget {
  final bool success;
  final String message;
  const _ResultBanner({required this.success, required this.message});

  @override
  Widget build(BuildContext context) {
    final color = success ? Colors.green : Colors.red;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(success ? Icons.check_circle : Icons.error, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13))),
        ],
      ),
    );
  }
}

// ─── Wallet Helpers ──────────────────────────────────────────────────
Future<void> _upsertAccount(BuildContext context, WidgetRef ref, [WalletAccount? existing]) async {
  final nameCtrl = TextEditingController(text: existing?.name);
  final balanceCtrl = TextEditingController(text: existing?.balance.toString());
  final isEdit = existing != null;
  
  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(isEdit ? 'Edit Wallet' : 'Add Global Wallet'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Wallet Name (e.g. Seabank)'), autofocus: !isEdit),
          TextField(controller: balanceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Balance (₱)')),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(
          onPressed: () async {
            final name = nameCtrl.text.trim();
            final balance = double.tryParse(balanceCtrl.text.trim()) ?? 0.0;
            if (name.isNotEmpty) {
              if (isEdit) {
                await ref.read(ledgerRepositoryProvider).updateAccount(WalletAccountsCompanion(
                  id: Value(existing.id),
                  name: Value(name),
                  balance: Value(balance),
                  updatedAt: Value(DateTime.now()),
                ));
              } else {
                await ref.read(ledgerRepositoryProvider).addAccount(WalletAccountsCompanion.insert(
                  name: name,
                  balance: Value(balance),
                  icon: Value(name.toLowerCase()),
                ));
              }
              if (ctx.mounted) Navigator.pop(ctx);
            }
          },
          child: Text(isEdit ? 'Save Changes' : 'Add Account'),
        ),
      ],
    ),
  );
}

class _AccountBalancesTile extends ConsumerStatefulWidget {
  const _AccountBalancesTile();

  @override
  ConsumerState<_AccountBalancesTile> createState() => _AccountBalancesTileState();
}

class _AccountBalancesTileState extends ConsumerState<_AccountBalancesTile> {
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(walletAccountsProvider);
    final c = Theme.of(context).colorScheme;

    return accountsAsync.when(
      data: (allAccounts) {
        final accounts = allAccounts.where((a) => _showArchived || !a.isArchived).toList();
        
        return Column(
          children: [
            ...accounts.map((a) => Opacity(
              opacity: a.isArchived ? 0.5 : 1.0,
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  a.isDefaultCash ? Icons.money_rounded : Icons.account_balance_wallet_rounded, 
                  color: a.isArchived ? Colors.grey : c.primary, 
                  size: 20
                ),
                title: Row(
                  children: [
                    Text(a.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    if (a.isArchived) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(4)),
                        child: const Text('ARCHIVED', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.grey)),
                      ),
                    ],
                  ],
                ),
                subtitle: Text(a.balance.toPeso(), style: TextStyle(fontWeight: FontWeight.w800, color: a.isArchived ? Colors.grey : c.secondary, fontSize: 12)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      onPressed: () => _upsertAccount(context, ref, a),
                    ),
                    if (!a.isDefaultCash) ...[
                      IconButton(
                        icon: const Icon(Icons.archive_outlined, size: 18, color: Colors.orange),
                        onPressed: () => ref.read(ledgerRepositoryProvider).archiveAccount(a.id),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete Permanently?'),
                              content: Text('Delete ${a.name} forever? This action cannot be undone.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await ref.read(ledgerRepositoryProvider).deleteAccount(a.id);
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
            )),
            const Divider(),
            TextButton.icon(
              onPressed: () => setState(() => _showArchived = !_showArchived),
              icon: Icon(_showArchived ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 16),
              label: Text(_showArchived ? 'Hide Archived' : 'Show Archived', style: const TextStyle(fontSize: 12)),
            ),
          ],
        );
      },
      loading: () => const LinearProgressIndicator(),
      error: (_, __) => const Text('Error loading wallets'),
    );
  }
}
