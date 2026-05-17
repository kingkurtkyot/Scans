import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/settings/data/settings_repository.dart';
import 'app_shell.dart';
import '../services/bootstrap_service.dart';
import 'package:my_store/shared/services/global_backup_service.dart';
import '../providers/core_providers.dart';
import '../database/app_database.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _storeNameCtrl = TextEditingController(text: 'My Store');
  final _aiKeyCtrl = TextEditingController();
  int _step = 0;
  bool _saving = false;

  final Map<String, bool> _categories = {
    'Beverages': true,
    'Food & Snacks': true,
    'Household': true,
    'Personal Care': true,
    'Services': false,
  };

  @override
  void dispose() {
    _storeNameCtrl.dispose();
    _aiKeyCtrl.dispose();
    super.dispose();
  }

  void _nextStep() => setState(() => _step++);
  void _prevStep() => setState(() => _step--);

  Future<void> _finishOnboarding() async {
    setState(() => _saving = true);
    final repo = ref.read(settingsRepositoryProvider);
    final db = ref.read(databaseProvider);
    
    // Save settings
    await repo.setValue('store_name', _storeNameCtrl.text.trim());
    await repo.setValue('ai_api_key', _aiKeyCtrl.text.trim());
    await repo.setValue('onboarding_complete', 'true');
    
    // Seed selected categories
    await db.batch((b) {
      for (final entry in _categories.entries) {
        if (entry.value) {
          b.insert(db.categories, CategoriesCompanion.insert(name: entry.key));
        }
      }
    });
    
    ref.invalidate(onboardingCompleteProvider);
    
    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AppShell()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _buildCurrentStep(c),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  if (_step > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _prevStep,
                        child: const Text('Back'),
                      ),
                    ),
                  if (_step > 0) const SizedBox(width: 12),
                  Expanded(
                    child: _step < 2
                        ? FilledButton(
                            onPressed: _nextStep,
                            child: const Text('Continue'),
                          )
                        : FilledButton.icon(
                            onPressed: _saving ? null : _finishOnboarding,
                            icon: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.rocket_launch),
                            label: Text(_saving ? 'Setting up...' : 'Start Using My Store'),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep(ColorScheme c) {
    switch (_step) {
      case 0: return _buildStep1(c);
      case 1: return _buildStepCategories(c);
      case 2: return _buildStep2(c);
      default: return const SizedBox();
    }
  }

  Widget _buildStep1(ColorScheme c) {
    return Column(
      key: const ValueKey(0),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.store, size: 80, color: c.primary),
        const SizedBox(height: 32),
        Text('Welcome to My Store', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Text('What is the name of your store?', style: TextStyle(color: c.outline)),
        const SizedBox(height: 32),
        TextField(
          controller: _storeNameCtrl,
          decoration: const InputDecoration(labelText: 'Store Name', border: OutlineInputBorder()),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        TextButton.icon(
          onPressed: () async {
            final result = await ref.read(globalBackupServiceProvider).restoreDatabase();
            if (result.startsWith('success_') && mounted) {
              ref.invalidate(onboardingCompleteProvider);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Database restored! Loading your store...')),
              );
            }
          },
          icon: const Icon(Icons.settings_backup_restore),
          label: const Text('Restore from Backup'),
        ),
      ],
    );
  }

  Widget _buildStepCategories(ColorScheme c) {
    return Column(
      key: const ValueKey(2),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.category, size: 80, color: c.tertiary),
        const SizedBox(height: 32),
        Text('Store Inventory', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Text('Select categories to seed your inventory:', style: TextStyle(color: c.outline)),
        const SizedBox(height: 32),
        Expanded(
          child: ListView(
            shrinkWrap: true,
            children: _categories.keys.map((cat) => CheckboxListTile(
              title: Text(cat),
              value: _categories[cat],
              onChanged: (val) => setState(() => _categories[cat] = val ?? false),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2(ColorScheme c) {
    return Column(
      key: const ValueKey(1),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.smart_toy, size: 80, color: c.secondary),
        const SizedBox(height: 32),
        Text('AI Features', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Text('My Store uses Google Gemini to automate inventory entry. Enter your API key below, or skip and set it up later.', style: TextStyle(color: c.outline), textAlign: TextAlign.center),
        const SizedBox(height: 32),
        TextField(
          controller: _aiKeyCtrl,
          decoration: const InputDecoration(labelText: 'Gemini API Key (Optional)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.key)),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => _aiKeyCtrl.clear(),
          child: const Text('Skip for now'),
        )
      ],
    );
  }
}
