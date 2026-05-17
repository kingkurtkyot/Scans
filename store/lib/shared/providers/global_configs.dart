import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:my_store/shared/services/global_export_service.dart';

final exportServiceProvider = Provider<GlobalExportService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return GlobalExportService(prefs);
});

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

// ─── AI Config (Gemini) ─────────────────────────────────────────────
final geminiKeyProvider = StateProvider<String?>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getString('ai_api_key');
});

final geminiModelProvider = StateProvider<String>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getString('ai_model') ?? 'gemini-2.5-flash';
});

// ─── Cloud Config (Supabase) ────────────────────────────────────────
final supabaseUrlProvider = StateProvider<String?>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getString('supabase_url');
});

final supabaseKeyProvider = StateProvider<String?>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getString('supabase_key');
});

final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  final url = ref.watch(supabaseUrlProvider);
  final key = ref.watch(supabaseKeyProvider);
  if (url == null || key == null || url.isEmpty || key.isEmpty) return null;
  return SupabaseClient(url, key);
});

// ─── Derived Status Providers ───────────────────────────────────────
final isAIConfiguredProvider = Provider<bool>((ref) {
  final key = ref.watch(geminiKeyProvider);
  return key != null && key.isNotEmpty;
});

final isCloudConfiguredProvider = Provider<bool>((ref) {
  final url = ref.watch(supabaseUrlProvider);
  final key = ref.watch(supabaseKeyProvider);
  return url != null && url.isNotEmpty && key != null && key.isNotEmpty;
});

// ─── Helper Functions ───────────────────────────────────────────────

/// Save Gemini config to SharedPreferences AND update StateProviders
Future<void> saveGeminiConfig(WidgetRef ref, String apiKey, String model) async {
  final prefs = ref.read(sharedPreferencesProvider);
  await prefs.setString('ai_api_key', apiKey);
  await prefs.setString('ai_model', model);
  ref.read(geminiKeyProvider.notifier).state = apiKey;
  ref.read(geminiModelProvider.notifier).state = model;
}

/// Save Supabase config to SharedPreferences AND update StateProviders
Future<void> saveSupabaseConfig(WidgetRef ref, String url, String anonKey) async {
  final prefs = ref.read(sharedPreferencesProvider);
  await prefs.setString('supabase_url', url);
  await prefs.setString('supabase_key', anonKey);
  ref.read(supabaseUrlProvider.notifier).state = url;
  ref.read(supabaseKeyProvider.notifier).state = anonKey;
}

// ─── UI / Theme Config ─────────────────────────────────────────────
final primaryColorProvider = StateProvider<Color>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final colorVal = prefs.getInt('primary_color') ?? Colors.blue.toARGB32();
  return Color(colorVal);
});

final themeProvider = Provider<ThemeData>((ref) {
  final seed = ref.watch(primaryColorProvider);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
    useMaterial3: true,
  );
});

final darkThemeProvider = Provider<ThemeData>((ref) {
  final seed = ref.watch(primaryColorProvider);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
    useMaterial3: true,
  );
});
