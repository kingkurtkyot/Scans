import 'package:intl/intl.dart';

/// Date formatting extensions
extension DateExtensions on DateTime {
  /// e.g. "May 11, 2026"
  String toReadable() => DateFormat.yMMMMd().format(this);

  /// e.g. "May 11, 2026 10:30 PM"
  String toReadableWithTime() => DateFormat.yMMMMd().add_jm().format(this);

  /// e.g. "10:30 PM"
  String toTime() => DateFormat.jm().format(this);

  /// e.g. "05/11/2026"
  String toShort() => DateFormat('MM/dd/yyyy').format(this);

  /// Relative time: "Just now", "2 hours ago", "Yesterday"
  String toRelative() {
    final now = DateTime.now();
    final diff = now.difference(this);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return toShort();
  }

  /// Check if this date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if expiring within N days
  bool isExpiringSoon({int days = 7}) {
    return difference(DateTime.now()).inDays <= days && isAfter(DateTime.now());
  }

  /// Check if already expired
  bool get isExpired => isBefore(DateTime.now());
}
