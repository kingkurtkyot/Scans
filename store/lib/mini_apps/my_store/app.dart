import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/providers/core_providers.dart';
import 'core/screens/app_shell.dart';
import 'core/screens/onboarding_screen.dart';
import 'core/services/bootstrap_service.dart';

/// Root application widget
class MyStoreApp extends ConsumerWidget {
  const MyStoreApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'My Store',
      debugShowCheckedModeBanner: false,
      theme: ref.watch(themeProvider),
      darkTheme: ref.watch(darkThemeProvider),
      themeMode: ThemeMode.system,
      home: Consumer(builder: (context, ref, _) {
        final complete = ref.watch(onboardingCompleteProvider);
        return complete.when(
          data: (isComplete) => isComplete ? const AppShell() : const OnboardingScreen(),
          loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, __) => const AppShell(), // Fallback
        );
      }),
    );
  }
}
