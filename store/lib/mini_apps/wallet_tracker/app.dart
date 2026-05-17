import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/providers/global_configs.dart';
import 'features/dashboard/presentation/wallet_dashboard.dart';

class WalletTrackerApp extends ConsumerWidget {
  const WalletTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Wallet Tracker',
      debugShowCheckedModeBanner: false,
      theme: ref.watch(themeProvider),
      darkTheme: ref.watch(darkThemeProvider),
      home: const WalletDashboard(),
    );
  }
}
