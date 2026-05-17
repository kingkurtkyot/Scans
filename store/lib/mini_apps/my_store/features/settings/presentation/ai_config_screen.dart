import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import '../data/settings_repository.dart';
import '../../activities/data/activity_providers.dart';
import 'package:my_store/mini_apps/my_store/core/services/activity_logger.dart';
import 'package:my_store/mini_apps/my_store/core/services/rate_limiter.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';

class AIConfigState {
  final String apiKey;
  final String selectedModel;
  final bool testing;
  final bool? testSuccess;
  final String? testResult;

  AIConfigState({
    this.apiKey = '',
    this.selectedModel = 'gemini-2.5-flash',
    this.testing = false,
    this.testSuccess,
    this.testResult,
  });

  AIConfigState copyWith({
    String? apiKey,
    String? selectedModel,
    bool? testing,
    bool? testSuccess,
    String? testResult,
  }) {
    return AIConfigState(
      apiKey: apiKey ?? this.apiKey,
      selectedModel: selectedModel ?? this.selectedModel,
      testing: testing ?? this.testing,
      testSuccess: testSuccess ?? this.testSuccess,
      testResult: testResult ?? this.testResult,
    );
  }
}

class AIConfigNotifier extends StateNotifier<AIConfigState> {
  final SettingsRepository _repo;
  final ActivityLogger _logger;
  
  AIConfigNotifier(this._repo, this._logger) : super(AIConfigState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final key = await _repo.getValue('ai_api_key');
    final model = await _repo.getValue('ai_model');
    state = state.copyWith(
      apiKey: key ?? '',
      selectedModel: model ?? 'gemini-2.5-flash',
    );
  }

  void setApiKey(String key) => state = state.copyWith(apiKey: key);
  void setModel(String model) => state = state.copyWith(selectedModel: model);

  Future<void> testConnection() async {
    if (state.apiKey.trim().isEmpty) {
      state = state.copyWith(testSuccess: false, testResult: 'Please enter your API key first.');
      return;
    }
    state = state.copyWith(testing: true, testSuccess: null, testResult: null);
    
    await ActionRateLimiter.preventDoubleTap('ai_test_connection', () async {
      try {
        final model = GenerativeModel(model: state.selectedModel, apiKey: state.apiKey.trim());
        final response = await model.generateContent([Content.text('Say "hello" in one word.')]);
        if (response.text != null && response.text!.isNotEmpty) {
          state = state.copyWith(testSuccess: true, testResult: 'System Ready! AI responded successfully.');
        } else {
          state = state.copyWith(testSuccess: false, testResult: 'AI responded but with empty content. Try a different model.');
        }
      } catch (e) {
        final msg = e.toString().toLowerCase();
        String fix;
        if (msg.contains('api') || msg.contains('key') || msg.contains('401') || msg.contains('invalid')) {
          fix = 'Your API key appears to be invalid. Double-check it at ai.google.dev';
        } else if (msg.contains('network') || msg.contains('socket') || msg.contains('connection')) {
          fix = 'No internet connection. Please check your Wi-Fi and try again.';
        } else if (msg.contains('quota') || msg.contains('429')) {
          fix = 'You\'ve hit the rate limit. Wait a minute and try again, or upgrade your plan.';
        } else {
          fix = 'Something went wrong. Make sure your key is correct and you have internet.';
        }
        state = state.copyWith(testSuccess: false, testResult: fix);
      } finally {
        state = state.copyWith(testing: false);
      }
    });
  }

  Future<void> saveSettings(WidgetRef ref, VoidCallback onSuccess) async {
    await ActionRateLimiter.preventDoubleTap('ai_save_settings', () async {
      final key = state.apiKey.trim();
      final model = state.selectedModel.trim();
      await _repo.setValue('ai_api_key', key);
      await _repo.setValue('ai_model', model);
      
      // Sync global providers
      ref.read(geminiKeyProvider.notifier).state = key;
      ref.read(geminiModelProvider.notifier).state = model;
      
      await _logger.logSettings('updated', 'Updated AI configuration (model: $model)');
      onSuccess();
    });
  }
}

final aiConfigProvider = StateNotifierProvider.autoDispose<AIConfigNotifier, AIConfigState>((ref) {
  return AIConfigNotifier(ref.watch(settingsRepositoryProvider), ref.watch(activityLoggerProvider));
});

class AIConfigScreen extends ConsumerWidget {
  const AIConfigScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(aiConfigProvider);
    final notifier = ref.read(aiConfigProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('AI Configuration')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (state.testSuccess != null) Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: state.testSuccess! ? Colors.green.withValues(alpha: 0.12) : Colors.red.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: state.testSuccess! ? Colors.green : Colors.red, width: 1.5),
          ),
          child: Row(children: [
            Icon(state.testSuccess! ? Icons.check_circle : Icons.error, color: state.testSuccess! ? Colors.green : Colors.red),
            const SizedBox(width: 12),
            Expanded(child: Text(state.testResult ?? '', style: TextStyle(color: state.testSuccess! ? Colors.green.shade700 : Colors.red.shade700, fontWeight: FontWeight.w600))),
          ]),
        ),

        TextFormField(
          initialValue: state.apiKey,
          onChanged: notifier.setApiKey,
          decoration: const InputDecoration(labelText: 'Gemini API Key', prefixIcon: Icon(Icons.key), helperText: 'Get your key at ai.google.dev'),
          obscureText: true,
        ),
        const SizedBox(height: 16),

        TextFormField(
          initialValue: state.selectedModel,
          onChanged: notifier.setModel,
          decoration: const InputDecoration(
            labelText: 'AI Model Name', 
            prefixIcon: Icon(Icons.smart_toy),
            helperText: 'e.g. gemini-1.5-flash, gemini-2.5-flash-exp',
          ),
        ),
        const SizedBox(height: 24),

        OutlinedButton.icon(
          onPressed: state.testing ? null : () => notifier.testConnection(),
          icon: state.testing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.wifi_tethering),
          label: Text(state.testing ? 'Testing...' : 'Test Connection'),
        ),
        const SizedBox(height: 16),

        FilledButton.icon(
          onPressed: state.testing ? null : () => notifier.saveSettings(ref, () => context.showSnack('AI settings saved!')),
          icon: const Icon(Icons.save),
          label: const Text('Save Settings'),
        ),
      ]),
    );
  }
}
