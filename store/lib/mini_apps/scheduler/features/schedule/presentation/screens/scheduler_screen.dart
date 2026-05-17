import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';
import 'package:my_store/mini_apps/scheduler/core/models/schedule_event.dart';
import 'package:my_store/mini_apps/scheduler/core/providers/scheduler_providers.dart';
import 'package:my_store/mini_apps/scheduler/features/schedule/presentation/widgets/scheduler_widgets.dart';
import 'package:my_store/mini_apps/scheduler/features/dashboard/presentation/screens/scheduler_dashboard_screen.dart';
import 'package:my_store/mini_apps/scheduler/features/settings/presentation/screens/scheduler_settings_screen.dart';
import 'package:my_store/mini_apps/scheduler/core/services/image_exporter.dart';

class SchedulerScreen extends ConsumerStatefulWidget {
  const SchedulerScreen({super.key});

  @override
  ConsumerState<SchedulerScreen> createState() => _SchedulerScreenState();
}

class _SchedulerScreenState extends ConsumerState<SchedulerScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _isSelectionMode = false;
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) _selectedIds.clear();
    });
  }

  void _toggleSelect(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isSelectionMode = false;
      } else {
        _selectedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheduleState = ref.watch(schedulerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Scheduler',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SchedulerDashboardScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SchedulerSettingsScreen())),
          ),
          if (_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _deleteSelected(),
            ),
          IconButton(
            icon: Icon(_isSelectionMode ? Icons.close : Icons.select_all),
            onPressed: _toggleSelectionMode,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: scheduleState.when(
        data: (events) {
          final now = DateTime.now();
          final upcoming = events.where((e) => e.parsedDateTime?.isAfter(now.subtract(const Duration(hours: 2))) ?? true).toList();
          final history = events.where((e) => e.parsedDateTime?.isBefore(now.subtract(const Duration(hours: 2))) ?? false).toList();
          
          final today = upcoming.where((e) => _isSameDay(e.parsedDateTime, now)).toList();
          final tomorrow = upcoming.where((e) => _isSameDay(e.parsedDateTime, now.add(const Duration(days: 1)))).toList();
          final later = upcoming.where((e) => 
            !_isSameDay(e.parsedDateTime, now) && 
            !_isSameDay(e.parsedDateTime, now.add(const Duration(days: 1)))
          ).toList();

          return Stack(
            children: [
              TabBarView(
                controller: _tabController,
                children: [
                  _buildUpcomingList(upcoming, today, tomorrow, later),
                  _buildHistoryList(history),
                ],
              ),
              // Hidden Exportable Containers for Upcoming groups
              if (upcoming.isNotEmpty) ...[
                _buildHiddenExporter('Due Today', today),
                _buildHiddenExporter('Tomorrow', tomorrow),
                ...upcoming.map((e) => e.date).toSet().map((date) => 
                  _buildHiddenExporter(date, upcoming.where((ev) => ev.date == date).toList())
                ),
              ],
            ],
          );
        },
        loading: () => _buildLoadingShimmer(),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddOptions(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Event'),
      ),
    );
  }

  Widget _buildUpcomingList(List<ScheduleEvent> events, List<ScheduleEvent> today, List<ScheduleEvent> tomorrow, List<ScheduleEvent> later) {
    if (events.isEmpty) return _buildEmptyState();

    // Group later events by Month, then by Date
    final monthGroups = <String, Map<String, List<ScheduleEvent>>>{};
    for (var e in later) {
      final monthName = e.parsedDateTime != null 
          ? DateFormat('MMMM yyyy').format(e.parsedDateTime!)
          : 'Later';
      
      monthGroups.putIfAbsent(monthName, () => {});
      monthGroups[monthName]!.putIfAbsent(e.date, () => []).add(e);
    }

    final sortedMonths = monthGroups.keys.toList()..sort((a, b) {
      // Sort months chronologically
      try {
        final d1 = DateFormat('MMMM yyyy').parse(a);
        final d2 = DateFormat('MMMM yyyy').parse(b);
        return d1.compareTo(d2);
      } catch (_) {
        return a.compareTo(b);
      }
    });

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (today.isNotEmpty) ...[
          _buildTimeframeHeader('Due Today', Colors.orange, today),
          ...today.map((e) => _buildEventCard(e)),
        ],
        if (tomorrow.isNotEmpty) ...[
          _buildTimeframeHeader('Tomorrow', Colors.blue, tomorrow),
          ...tomorrow.map((e) => _buildEventCard(e)),
        ],
        ...sortedMonths.expand((month) {
          final dateGroups = monthGroups[month]!;
          final sortedDates = dateGroups.keys.toList()..sort((a, b) => a.compareTo(b));
          
          return [
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 8, left: 4),
              child: Text(
                month.toUpperCase(), 
                style: GoogleFonts.poppins(
                  fontSize: 16, 
                  fontWeight: FontWeight.w900, 
                  color: Colors.grey,
                  letterSpacing: 1.2
                )
              ),
            ),
            ...sortedDates.expand((date) => [
              _buildTimeframeHeader(date, Colors.grey, dateGroups[date]!),
              ...dateGroups[date]!.map((e) => _buildEventCard(e)),
            ]),
          ];
        }),
      ],
    );
  }

  final Map<String, GlobalKey> _exportKeys = {};

  Widget _buildHiddenExporter(String title, List<ScheduleEvent> events) {
    if (events.isEmpty) return const SizedBox.shrink();
    final key = _exportKeys.putIfAbsent(title, () => GlobalKey());
    return Positioned(
      left: -1000,
      top: -1000,
      child: RepaintBoundary(
        key: key,
        child: ExportableScheduleCard(
          date: events.first.date,
          events: events,
        ),
      ),
    );
  }

  Widget _buildTimeframeHeader(String title, Color color, List<ScheduleEvent> events) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: color,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(Icons.ios_share_rounded, size: 20, color: color),
            onPressed: () {
              final key = _exportKeys[title];
              if (key != null) {
                ScheduleImageExporter.exportToImage(
                  key, 
                  'Schedule_${title.replaceAll(' ', '_')}',
                );
              }
            },
            tooltip: 'Export as PNG',
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(ScheduleEvent event) {
    return ScheduleEventCard(
      event: event,
      isSelected: _selectedIds.contains(event.id),
      isSelectionMode: _isSelectionMode,
      onToggleSelect: () => _toggleSelect(event.id),
      onTap: () {
        if (_isSelectionMode) {
          _toggleSelect(event.id);
        } else {
          _showEditSheet(event);
        }
      },
      onLongPress: () {
        if (!_isSelectionMode) {
          setState(() {
            _isSelectionMode = true;
            _selectedIds.add(event.id);
          });
        }
      },
    );
  }

  bool _isSameDay(DateTime? d1, DateTime d2) {
    if (d1 == null) return false;
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  void _showEditSheet(ScheduleEvent event) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ManualEntrySheet(
        initialEvent: event,
        onAdd: (updatedEvent) {
          ref.read(schedulerProvider.notifier).updateEvent(updatedEvent);
        },
      ),
    );
  }

  Widget _buildHistoryList(List<ScheduleEvent> events) {
    if (events.isEmpty) return _buildEmptyState();
    
    // Grouping logic for history remains
    final groups = <String, List<ScheduleEvent>>{};
    for (var e in events) {
      groups.putIfAbsent(e.date, () => []).add(e);
    }
    final sortedDates = groups.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedDates.length,
      itemBuilder: (context, index) {
        final date = sortedDates[index];
        final groupEvents = groups[date]!;
        return HistoryGroupCard(date: date, count: groupEvents.length, events: groupEvents);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_note, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('No events found', style: GoogleFonts.poppins(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          height: 100,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Future<void> _deleteSelected() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Events'),
        content: Text('Delete ${_selectedIds.length} selected events?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(schedulerProvider.notifier).deleteEvents(_selectedIds.toList());
      setState(() {
        _selectedIds.clear();
        _isSelectionMode = false;
      });
    }
  }

  void _showAddOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => AddEventBottomSheet(
        onManualAdd: (event) => ref.read(schedulerProvider.notifier).addEvent(event),
        onAIAdd: (events) => ref.read(schedulerProvider.notifier).addEvents(events),
      ),
    );
  }
}
