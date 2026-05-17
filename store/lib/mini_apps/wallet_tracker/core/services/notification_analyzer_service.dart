import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:notification_listener_service/notification_listener_service.dart';
import 'package:notification_listener_service/notification_event.dart';
import 'package:drift/drift.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../database/wallet_database.dart';
import '../../features/ledger/data/ledger_repository.dart';

/// Monitored wallet/bank app package names
class MonitoredApps {
  static const Map<String, String> defaultApps = {
    'com.globe.gcash': 'GCash',
    'com.paymaya': 'Maya',
    'com.bdo.retailinternetbanking': 'BDO',
    'com.bpi.ng.app': 'BPI',
    'com.unionbankph': 'UnionBank',
    'ph.com.metrobank.mcc': 'Metrobank',
    'com.lbp.mobilebanking': 'Landbank',
    'com.rcbc.mobilebanking': 'RCBC',
    'com.eastwestbanker.mobile': 'EastWest',
    'com.chinabank.app': 'Chinabank',
    'com.psbank.mobile': 'PSBank',
    'com.robinsonsbank.app': 'Robinsons Bank',
    'com.securitybank.app': 'Security Bank',
    'com.coins.ph': 'Coins.ph',
    'com.shopee.pay': 'ShopeePay',
    'com.grab.merchant': 'GrabPay',
  };
}

/// Represents a captured notification event
class CapturedNotification {
  final String packageName;
  final String appName;
  final String? title;
  final String? content;
  final DateTime timestamp;
  final String status; // 'logged', 'pending', 'skipped', 'failed'
  final String? errorMessage;

  CapturedNotification({
    required this.packageName,
    required this.appName,
    this.title,
    this.content,
    required this.timestamp,
    required this.status,
    this.errorMessage,
  });
}

/// Core service that listens to notifications and uses AI to parse transactions
class NotificationAnalyzerService {
  final String apiKey;
  final String modelName;
  final LedgerRepository ledgerRepo;
  
  StreamSubscription? _subscription;
  final _capturedNotifications = <CapturedNotification>[];
  final _notificationStreamController = StreamController<List<CapturedNotification>>.broadcast();

  /// Set of enabled package names to monitor
  Set<String> enabledApps;

  NotificationAnalyzerService({
    required this.apiKey,
    required this.modelName,
    required this.ledgerRepo,
    Set<String>? enabledApps,
  }) : enabledApps = enabledApps ?? MonitoredApps.defaultApps.keys.toSet();

  /// Stream of captured notifications for the UI
  Stream<List<CapturedNotification>> get capturedStream => _notificationStreamController.stream;

  /// Current list of captured notifications
  List<CapturedNotification> get captured => List.unmodifiable(_capturedNotifications);

  /// Check if notification permission is granted
  Future<bool> isPermissionGranted() async {
    try {
      return await NotificationListenerService.isPermissionGranted();
    } catch (e) {
      debugPrint('Permission check failed: $e');
      return false;
    }
  }

  /// Request notification access permission
  Future<bool> requestPermission() async {
    try {
      return await NotificationListenerService.requestPermission();
    } catch (e) {
      debugPrint('Permission request failed: $e');
      return false;
    }
  }

  /// Start listening to notifications
  void startListening() {
    _subscription?.cancel();
    _subscription = NotificationListenerService.notificationsStream.listen(
      _onNotificationReceived,
      onError: (e) => debugPrint('Notification stream error: $e'),
    );
    debugPrint('NotificationAnalyzer: Started listening');
  }

  /// Stop listening
  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
    debugPrint('NotificationAnalyzer: Stopped listening');
  }

  /// Process an incoming notification
  Future<void> _onNotificationReceived(ServiceNotificationEvent event) async {
    // Filter: only process from monitored apps
    if (event.packageName == null || !enabledApps.contains(event.packageName)) return;
    // Skip removal events
    if (event.hasRemoved == true) return;

    final appName = MonitoredApps.defaultApps[event.packageName] ?? event.packageName!;
    final title = event.title;
    final content = event.content;

    // Skip empty notifications
    if ((title == null || title.isEmpty) && (content == null || content.isEmpty)) return;

    debugPrint('NotificationAnalyzer: Captured from $appName — $title: $content');

    try {
      // Parse with Gemini AI
      final data = await _analyzeNotification(title ?? '', content ?? '', appName);
      
      if (data == null) {
        _addCaptured(CapturedNotification(
          packageName: event.packageName!,
          appName: appName,
          title: title,
          content: content,
          timestamp: DateTime.now(),
          status: 'skipped',
          errorMessage: 'AI could not extract transaction data',
        ));
        return;
      }

      // Duplicate detection
      final isDupe = await ledgerRepo.isDuplicate(data.amount, data.sender, DateTime.now());
      if (isDupe) {
        _addCaptured(CapturedNotification(
          packageName: event.packageName!,
          appName: appName,
          title: title,
          content: content,
          timestamp: DateTime.now(),
          status: 'skipped',
          errorMessage: 'Duplicate detected',
        ));
        return;
      }

      // Insert as pending
      await ledgerRepo.addEntry(WalletLedgerCompanion.insert(
        date: Value(DateTime.now()),
        type: data.type,
        amount: data.amount,
        fee: data.fee,
        senderRecipient: data.sender,
        refNo: Value(data.refNo),
        mobileNo: Value(data.mobileNo),
        mop: data.mop.isNotEmpty ? data.mop : appName,
        status: const Value('pending'),
        notes: Value('Auto-captured from $appName notification'),
      ));

      _addCaptured(CapturedNotification(
        packageName: event.packageName!,
        appName: appName,
        title: title,
        content: content,
        timestamp: DateTime.now(),
        status: 'logged',
      ));
    } catch (e) {
      _addCaptured(CapturedNotification(
        packageName: event.packageName!,
        appName: appName,
        title: title,
        content: content,
        timestamp: DateTime.now(),
        status: 'failed',
        errorMessage: e.toString(),
      ));
    }
  }

  /// Use Gemini to analyze notification text
  Future<_ParsedNotification?> _analyzeNotification(String title, String content, String appName) async {
    try {
      final model = GenerativeModel(model: modelName, apiKey: apiKey);
      final prompt = '''Analyze this mobile wallet notification from $appName.
Title: $title
Content: $content

Extract the transaction details and return ONLY valid JSON:
{"sender": "Name", "amount": 0.0, "fee": 0.0, "type": "Cash In|Cash Out|Load|Bills|Bank Transfer", "mop": "$appName", "refNo": "...", "mobileNo": "..."}

Rules:
- "type" must be one of: Cash In, Cash Out, Load, Bills, Bank Transfer
- If you receive money, type is "Cash In". If you send money, type is "Cash Out".
- If the notification is NOT about a financial transaction (e.g. promo, OTP, marketing), return: {"skip": true}
- Set null for fields you cannot determine''';

      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '{}';
      final jsonStr = _extractJson(text);
      final parsed = json.decode(jsonStr) as Map<String, dynamic>;

      if (parsed['skip'] == true) return null;

      final amount = (parsed['amount'] as num?)?.toDouble() ?? 0.0;
      if (amount <= 0) return null; // No valid amount

      return _ParsedNotification(
        sender: parsed['sender']?.toString() ?? 'Unknown',
        amount: amount,
        fee: (parsed['fee'] as num?)?.toDouble() ?? 0.0,
        type: parsed['type']?.toString() ?? 'Cash In',
        mop: parsed['mop']?.toString() ?? appName,
        refNo: parsed['refNo']?.toString(),
        mobileNo: parsed['mobileNo']?.toString(),
      );
    } catch (e) {
      debugPrint('AI notification analysis failed: $e');
      return null;
    }
  }

  String _extractJson(String text) {
    var cleaned = text.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceFirst(RegExp(r'^```\w*\n?'), '').replaceFirst(RegExp(r'\n?```$'), '');
    }
    return cleaned.trim();
  }

  void _addCaptured(CapturedNotification notification) {
    _capturedNotifications.insert(0, notification);
    // Keep only last 50
    if (_capturedNotifications.length > 50) _capturedNotifications.removeLast();
    _notificationStreamController.add(List.unmodifiable(_capturedNotifications));
  }

  void dispose() {
    stopListening();
    _notificationStreamController.close();
  }
}

class _ParsedNotification {
  final String sender;
  final double amount;
  final double fee;
  final String type;
  final String mop;
  final String? refNo;
  final String? mobileNo;

  _ParsedNotification({
    required this.sender,
    required this.amount,
    required this.fee,
    required this.type,
    required this.mop,
    this.refNo,
    this.mobileNo,
  });
}
