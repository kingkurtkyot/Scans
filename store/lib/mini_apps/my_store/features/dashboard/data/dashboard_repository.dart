import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';

// ─── Data models ───

class AlertItem {
  final String name;
  final String detail;

  AlertItem({required this.name, required this.detail});
}

class DashboardStats {
  final double cashOnHand;
  final double pendingUtang;
  final double inventoryValue;
  final double walletBalance;
  final double totalWealth;
  final List<AlertItem> lowStockItems;
  final List<AlertItem> expiringItems;
  final int todaySalesCount;
  final double todayRevenue;
  final List<double> weeklySales;

  DashboardStats({
    required this.cashOnHand,
    required this.pendingUtang,
    required this.inventoryValue,
    required this.walletBalance,
    required this.totalWealth,
    required this.lowStockItems,
    required this.expiringItems,
    required this.todaySalesCount,
    required this.todayRevenue,
    required this.weeklySales,
  });
}

// ─── Repository ───

class DashboardRepository {
  final AppDatabase _db;

  DashboardRepository(this._db);

  Future<DashboardStats> getStats() async {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);

    // Cash on hand = wallet account where platform = 'cash'
    final cashAccounts = await (_db.select(_db.walletAccounts)
          ..where((w) => w.platform.equals('cash')))
        .get();
    final cashOnHand = cashAccounts.fold<double>(0, (sum, w) => sum + w.balance);

    // Pending utang = sum of (totalAmount - amountPaid) for open/partial credit entries
    final openCredits = await (_db.select(_db.creditEntries)
          ..where((c) => c.status.isIn(['open', 'partial'])))
        .get();
    final pendingUtang = openCredits.fold<double>(
        0, (sum, c) => sum + (c.totalAmount - c.amountPaid));

    // Inventory cost value = sum of (costPrice ?? sellingPrice) * stock
    final items = await (_db.select(_db.items)
          ..where((i) => i.isArchived.equals(false)))
        .get();
    final inventoryValue = items.fold<double>(
        0, (sum, i) => sum + (i.costPrice ?? i.sellingPrice) * i.stock);

    // Digital wallet balance = non-cash wallet accounts
    final digitalWallets = await (_db.select(_db.walletAccounts)
          ..where((w) => w.platform.isNotIn(['cash']) & w.isArchived.equals(false)))
        .get();
    final walletBalance = digitalWallets.fold<double>(0, (sum, w) => sum + w.balance);

    // Total Wealth = Sum of all assets
    final totalWealth = cashOnHand + pendingUtang + inventoryValue + walletBalance;

    // Low stock items (stock <= reorderLevel)
    final lowStock = items
        .where((i) => i.stock <= i.reorderLevel)
        .map((i) => AlertItem(name: i.name, detail: '${i.stock} ${i.unit} left'))
        .toList();

    // Expiring soon (within 7 days)
    final weekFromNow = now.add(const Duration(days: 7));
    final expiring = items
        .where((i) => i.expiryDate != null && i.expiryDate!.isBefore(weekFromNow))
        .map((i) {
      final daysLeft = i.expiryDate!.difference(now).inDays;
      final detail = daysLeft < 0 ? 'EXPIRED' : '$daysLeft days left';
      return AlertItem(name: i.name, detail: detail);
    }).toList();

    // Today's sales
    final todayTransactions = await (_db.select(_db.transactions)
          ..where((t) =>
              t.createdAt.isBiggerOrEqualValue(startOfToday) &
              t.status.isIn(['completed', 'credit']) &
              t.isArchived.equals(false)))
        .get();
    final todayRevenue = todayTransactions.fold<double>(0, (sum, t) => sum + t.totalAmount);

    // Weekly sales (Last 7 days including today)
    final weeklySales = <double>[];
    for (int i = 6; i >= 0; i--) {
      final day = startOfToday.subtract(Duration(days: i));
      final nextDay = day.add(const Duration(days: 1));
      final dayTxns = await (_db.select(_db.transactions)
            ..where((t) =>
                t.createdAt.isBiggerOrEqualValue(day) &
                t.createdAt.isSmallerThanValue(nextDay) &
                t.status.isIn(['completed', 'credit']) &
                t.isArchived.equals(false)))
          .get();
      weeklySales.add(dayTxns.fold<double>(0, (sum, t) => sum + t.totalAmount));
    }

    return DashboardStats(
      cashOnHand: cashOnHand,
      pendingUtang: pendingUtang,
      inventoryValue: inventoryValue,
      walletBalance: walletBalance,
      totalWealth: totalWealth,
      lowStockItems: lowStock,
      expiringItems: expiring,
      todaySalesCount: todayTransactions.length,
      todayRevenue: todayRevenue,
      weeklySales: weeklySales,
    );
  }
}

// ─── Providers ───

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(databaseProvider));
});

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) {
  return ref.watch(dashboardRepositoryProvider).getStats();
});
