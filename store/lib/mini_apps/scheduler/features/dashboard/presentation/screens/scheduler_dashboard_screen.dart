import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/shared/extensions/date_extensions.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:my_store/mini_apps/scheduler/core/providers/scheduler_providers.dart';
import 'package:my_store/mini_apps/scheduler/core/models/schedule_event.dart';
import 'package:my_store/shared/widgets/mini_app_activity_screen.dart';

class SchedulerDashboardScreen extends ConsumerWidget {
  const SchedulerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduleState = ref.watch(schedulerProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Scheduler Insights', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      body: scheduleState.when(
        data: (events) {
          final upcomingCount = events.where((e) => e.parsedDateTime?.isAfter(DateTime.now()) ?? true).length;
          final totalCount = events.length;
          
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildStatGrid(upcomingCount, totalCount),
              const SizedBox(height: 24),
              _buildSectionHeader('Weekly Activity'),
              _buildChart(colorScheme, events),
              const SizedBox(height: 24),
              _buildSectionHeader(
                'Recent Activity', 
                onViewAll: () => Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => const MiniAppActivityScreen(
                    title: 'Scheduler Activity', 
                    modules: ['scheduler'],
                  )),
                ),
              ),
              _buildActivitySummary(ref),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildStatGrid(int upcoming, int total) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Upcoming',
            upcoming.toString(),
            Icons.event_available_rounded,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Total Managed',
            total.toString(),
            Icons.all_inbox_rounded,
            Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: color.withValues(alpha: 0.7))),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onViewAll}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
          if (onViewAll != null)
            TextButton(
              onPressed: onViewAll,
              child: const Text('View All'),
            ),
        ],
      ),
    );
  }

  Widget _buildChart(ColorScheme colorScheme, List<ScheduleEvent> events) {
    // Basic day-of-week grouping for the chart
    final dayCounts = <int, int>{};
    for (var e in events) {
      if (e.parsedDateTime != null) {
        final day = e.parsedDateTime!.weekday;
        dayCounts[day] = (dayCounts[day] ?? 0) + 1;
      }
    }

    return Container(
      height: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(24),
      ),
      child: BarChart(
        BarChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(7, (i) {
            final count = dayCounts[i + 1] ?? 0;
            return BarChartGroupData(
              x: i,
              barRods: [BarChartRodData(toY: count.toDouble(), color: colorScheme.primary, width: 16)],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildActivitySummary(WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final recentLogs = (db.select(db.activityLogs)
      ..where((l) => l.module.equals('scheduler'))
      ..orderBy([(a) => OrderingTerm.desc(a.timestamp)])
      ..limit(3)).watch();

    return StreamBuilder(
      stream: recentLogs,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Card(child: ListTile(title: Text('No recent activity')));
        }
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Column(
            children: snapshot.data!.map((log) => _buildActivityTile(
              log.description, 
              log.timestamp.toRelative(), 
              _iconForAction(log.action)
            )).toList(),
          ),
        );
      },
    );
  }

  IconData _iconForAction(String action) {
    switch (action) {
      case 'created': return Icons.add_circle_outline;
      case 'updated': return Icons.edit_note_rounded;
      case 'deleted': return Icons.delete_outline;
      default: return Icons.info_outline;
    }
  }

  Widget _buildActivityTile(String title, String time, IconData icon) {
    return ListTile(
      leading: CircleAvatar(child: Icon(icon, size: 16)),
      title: Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text(time, style: GoogleFonts.poppins(fontSize: 12)),
    );
  }
}
