import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import 'package:my_store/shared/extensions/num_extensions.dart';
import 'package:my_store/shared/extensions/date_extensions.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/database/wallet_database.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/providers/wallet_providers.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/services/notification_analyzer_service.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/ledger/data/ledger_repository.dart';

class NotificationAnalyzerScreen extends ConsumerStatefulWidget {
  const NotificationAnalyzerScreen({super.key});

  @override
  ConsumerState<NotificationAnalyzerScreen> createState() => _NotificationAnalyzerScreenState();
}

class _NotificationAnalyzerScreenState extends ConsumerState<NotificationAnalyzerScreen> {
  bool _permissionGranted = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final analyzer = ref.read(notificationAnalyzerProvider);
    if (analyzer == null) return;
    final granted = await analyzer.isPermissionGranted();
    if (mounted) setState(() => _permissionGranted = granted);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final analyzer = ref.watch(notificationAnalyzerProvider);
    final pendingAsync = ref.watch(pendingTransactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Analyzer'),
        actions: [
          if (analyzer != null)
            IconButton(
              icon: Icon(_isListening ? Icons.stop_circle : Icons.play_circle, 
                color: _isListening ? Colors.red : Colors.green, size: 28),
              onPressed: () {
                setState(() {
                  if (_isListening) {
                    analyzer.stopListening();
                    _isListening = false;
                  } else {
                    analyzer.startListening();
                    _isListening = true;
                  }
                });
              },
              tooltip: _isListening ? 'Stop Listening' : 'Start Listening',
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ─── Permission Status ────────────────
          _PermissionCard(
            isGranted: _permissionGranted,
            onRequestPermission: () async {
              final analyzer = ref.read(notificationAnalyzerProvider);
              if (analyzer == null) {
                context.showSnack('AI not configured. Set your Gemini API key in Super App Settings.', isError: true);
                return;
              }
              final granted = await analyzer.requestPermission();
              if (mounted) setState(() => _permissionGranted = granted);
            },
          ),
          const SizedBox(height: 16),

          // ─── AI Status ────────────────────────
          if (analyzer == null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_rounded, color: Colors.orange),
                  SizedBox(width: 12),
                  Expanded(child: Text(
                    'Gemini AI key required. Configure it in Super App Settings to enable notification analysis.',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  )),
                ],
              ),
            ),

          if (analyzer != null) ...[
            const SizedBox(height: 8),
            // ─── Listening Status ───────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isListening ? Colors.green.withValues(alpha: 0.08) : c.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _isListening ? Colors.green.withValues(alpha: 0.4) : c.outlineVariant),
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _isListening ? Colors.green : Colors.grey,
                      shape: BoxShape.circle,
                      boxShadow: _isListening ? [BoxShadow(color: Colors.green.withValues(alpha: 0.5), blurRadius: 6)] : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _isListening ? 'Actively monitoring notifications...' : 'Analyzer is stopped',
                    style: TextStyle(fontWeight: FontWeight.w600, color: _isListening ? Colors.green : c.outline),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ─── Monitored Apps ─────────────────
            Row(
              children: [
                Icon(Icons.apps_rounded, size: 18, color: c.primary),
                const SizedBox(width: 8),
                Text('Monitored Apps', style: TextStyle(fontWeight: FontWeight.w800, color: c.primary)),
              ],
            ),
            const SizedBox(height: 8),
            _MonitoredAppsChips(
              enabledApps: analyzer.enabledApps,
              onToggle: (pkg) {
                setState(() {
                  if (analyzer.enabledApps.contains(pkg)) {
                    analyzer.enabledApps.remove(pkg);
                  } else {
                    analyzer.enabledApps.add(pkg);
                  }
                });
              },
            ),
            const SizedBox(height: 24),

            // ─── Pending Review ─────────────────
            Row(
              children: [
                Icon(Icons.pending_actions_rounded, size: 18, color: Colors.orange),
                const SizedBox(width: 8),
                const Text('Pending Review', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.orange)),
              ],
            ),
            const SizedBox(height: 8),
            pendingAsync.when(
              data: (pending) {
                if (pending.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: c.surfaceContainerLow, borderRadius: BorderRadius.circular(12)),
                    child: Center(child: Text('No pending transactions', style: TextStyle(color: c.outline))),
                  );
                }
                return Column(
                  children: pending.map((e) => _PendingCard(entry: e)).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 24),

            // ─── Live Feed ──────────────────────
            Row(
              children: [
                Icon(Icons.feed_rounded, size: 18, color: c.primary),
                const SizedBox(width: 8),
                Text('Live Feed', style: TextStyle(fontWeight: FontWeight.w800, color: c.primary)),
              ],
            ),
            const SizedBox(height: 8),
            StreamBuilder<List<CapturedNotification>>(
              stream: analyzer.capturedStream,
              initialData: analyzer.captured,
              builder: (context, snapshot) {
                final notifications = snapshot.data ?? [];
                if (notifications.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: c.surfaceContainerLow, borderRadius: BorderRadius.circular(12)),
                    child: Center(child: Text('No notifications captured yet. Start the analyzer to begin.', style: TextStyle(color: c.outline), textAlign: TextAlign.center)),
                  );
                }
                return Column(
                  children: notifications.take(20).map((n) => _NotificationFeedItem(notification: n)).toList(),
                );
              },
            ),
          ],
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ─── Permission Card ────────────────────────────────────────────────

class _PermissionCard extends StatelessWidget {
  final bool isGranted;
  final VoidCallback onRequestPermission;
  const _PermissionCard({required this.isGranted, required this.onRequestPermission});

  @override
  Widget build(BuildContext context) {
    final color = isGranted ? Colors.green : Colors.red;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(isGranted ? Icons.verified_user_rounded : Icons.gpp_bad_rounded, color: color, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isGranted ? 'Notification Access Granted' : 'Notification Access Required',
                  style: TextStyle(fontWeight: FontWeight.w800, color: color),
                ),
                const SizedBox(height: 4),
                Text(
                  isGranted
                      ? 'The app can read wallet notifications.'
                      : 'Enable notification access to auto-capture transactions.',
                  style: TextStyle(fontSize: 12, color: color.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
          if (!isGranted)
            FilledButton(
              onPressed: onRequestPermission,
              style: FilledButton.styleFrom(backgroundColor: color),
              child: const Text('Enable'),
            ),
        ],
      ),
    );
  }
}

// ─── Monitored Apps Chips ───────────────────────────────────────────

class _MonitoredAppsChips extends StatelessWidget {
  final Set<String> enabledApps;
  final void Function(String packageName) onToggle;
  const _MonitoredAppsChips({required this.enabledApps, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: MonitoredApps.defaultApps.entries.map((entry) {
        final isEnabled = enabledApps.contains(entry.key);
        return FilterChip(
          label: Text(entry.value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isEnabled ? Colors.white : null)),
          selected: isEnabled,
          onSelected: (_) => onToggle(entry.key),
          selectedColor: Colors.teal,
          checkmarkColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        );
      }).toList(),
    );
  }
}

// ─── Pending Transaction Card ───────────────────────────────────────

class _PendingCard extends ConsumerWidget {
  final WalletLedgerData entry;
  const _PendingCard({required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.orange.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.pending_actions, color: Colors.orange, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(entry.senderRecipient, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                Text(entry.amount.toPeso(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 4),
            Text('${entry.type} · ${entry.mop} · ${entry.date.toRelative()}', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.outline)),
            if (entry.notes != null) Text(entry.notes!, style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Theme.of(context).colorScheme.outline)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () async {
                    await ref.read(ledgerRepositoryProvider).archiveEntry(entry.id);
                    if (context.mounted) context.showSnack('Discarded');
                  },
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('Discard'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () async {
                    await ref.read(ledgerRepositoryProvider).confirmEntry(entry.id);
                    if (context.mounted) context.showSnack('Transaction confirmed! ✅');
                  },
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Confirm'),
                  style: FilledButton.styleFrom(backgroundColor: Colors.green),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Live Feed Item ─────────────────────────────────────────────────

class _NotificationFeedItem extends StatelessWidget {
  final CapturedNotification notification;
  const _NotificationFeedItem({required this.notification});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    Color statusColor;
    IconData statusIcon;
    switch (notification.status) {
      case 'logged':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'pending':
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
        break;
      case 'skipped':
        statusColor = Colors.grey;
        statusIcon = Icons.skip_next;
        break;
      default:
        statusColor = Colors.red;
        statusIcon = Icons.error;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(statusIcon, size: 18, color: statusColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notification.appName, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: statusColor)),
                if (notification.title != null)
                  Text(notification.title!, style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                if (notification.content != null)
                  Text(notification.content!, style: TextStyle(fontSize: 11, color: c.outline), maxLines: 1, overflow: TextOverflow.ellipsis),
                if (notification.errorMessage != null)
                  Text(notification.errorMessage!, style: const TextStyle(fontSize: 10, color: Colors.red, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(notification.timestamp.toRelative(), style: TextStyle(fontSize: 10, color: c.outline)),
        ],
      ),
    );
  }
}
