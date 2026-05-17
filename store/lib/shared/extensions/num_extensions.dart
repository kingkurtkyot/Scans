import 'package:intl/intl.dart';

/// Currency formatting extension
extension NumFormatting on num {
  /// Format as Philippine Peso: ₱1,234.56
  String toPeso() => '₱${NumberFormat('#,##0.00').format(this)}';

  /// Format as compact: 1.2K, 3.4M
  String toCompact() => NumberFormat.compact().format(this);
}
