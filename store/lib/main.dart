import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'launcher/presentation/launcher_screen.dart';
import 'shared/providers/global_configs.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPrefs = await SharedPreferences.getInstance();
  
  // Initialize Supabase if configured
  final supabaseUrl = sharedPrefs.getString('supabase_url');
  final supabaseKey = sharedPrefs.getString('supabase_key');
  if (supabaseUrl != null && supabaseKey != null) {
    try {
      await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
    } catch (e) {
      debugPrint('Supabase init failed: $e');
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      ],
      child: const SuperApp(),
    ),
  );
}

class SuperApp extends ConsumerWidget {
  const SuperApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final darkTheme = ref.watch(darkThemeProvider);

    return MaterialApp(
      title: 'Super App',
      theme: theme,
      darkTheme: darkTheme,
      home: const LauncherScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
