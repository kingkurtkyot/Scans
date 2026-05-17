import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_store/shared/providers/ai_providers.dart';
import 'package:my_store/mini_apps/scheduler/core/services/image_exporter.dart';
import 'package:my_store/mini_apps/scheduler/core/models/schedule_event.dart';

class ScheduleEventCard extends StatelessWidget {
  final ScheduleEvent event;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onToggleSelect;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const ScheduleEventCard({
    super.key,
    required this.event,
    this.isSelected = false,
    this.isSelectionMode = false,
    required this.onToggleSelect,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: isSelected ? colorScheme.primaryContainer : colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isSelected 
            ? BorderSide(color: colorScheme.primary, width: 2)
            : BorderSide(color: colorScheme.outlineVariant, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              _buildDateBadge(colorScheme),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.theme,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded, size: 14, color: colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(
                          event.time,
                          style: GoogleFonts.inter(fontSize: 13, color: colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.location_on_outlined, size: 14, color: colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.location,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 13, color: colorScheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isSelectionMode)
                Checkbox(
                  value: isSelected,
                  onChanged: (_) => onToggleSelect(),
                  shape: const CircleBorder(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateBadge(ColorScheme colorScheme) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            event.date.split('/').last, // Simple day display
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
          Text(
            event.dayOfWeek.substring(0, 3).toUpperCase(),
            style: GoogleFonts.poppins(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class HistoryGroupCard extends StatefulWidget {
  final String date;
  final int count;
  final List<ScheduleEvent> events;

  const HistoryGroupCard({super.key, required this.date, required this.count, required this.events});

  @override
  State<HistoryGroupCard> createState() => _HistoryGroupCardState();
}

class _HistoryGroupCardState extends State<HistoryGroupCard> {
  bool _isExpanded = false;
  final GlobalKey _exportKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Stack(
      children: [
        // Hidden widget for export (must be in the paint tree to be captured)
        Positioned(
          left: -1000,
          child: RepaintBoundary(
            key: _exportKey,
            child: ExportableScheduleCard(
              date: widget.date,
              events: widget.events,
            ),
          ),
        ),
        Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colorScheme.outlineVariant, width: 1),
          ),
          child: Column(
            children: [
              ListTile(
                onTap: () => setState(() => _isExpanded = !_isExpanded),
                leading: Icon(Icons.history_rounded, color: colorScheme.primary),
                title: Text(widget.date, style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                subtitle: Text('${widget.count} events', style: GoogleFonts.poppins(fontSize: 12)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.ios_share_rounded, size: 20),
                      onPressed: () => ScheduleImageExporter.exportToImage(
                        _exportKey, 
                        'Schedule_${widget.date.replaceAll('/', '_')}',
                      ),
                    ),
                    Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
                  ],
                ),
              ),
              if (_isExpanded)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: widget.events.map((e) => _buildSubEvent(e, colorScheme)).toList(),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSubEvent(ScheduleEvent event, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.circle, size: 8, color: colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              event.theme,
              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            event.time,
            style: GoogleFonts.inter(fontSize: 12, color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class AddEventBottomSheet extends ConsumerStatefulWidget {
  final Function(ScheduleEvent) onManualAdd;
  final Function(List<ScheduleEvent>) onAIAdd;

  const AddEventBottomSheet({
    super.key,
    required this.onManualAdd,
    required this.onAIAdd,
  });

  @override
  ConsumerState<AddEventBottomSheet> createState() => _AddEventBottomSheetState();
}

class _AddEventBottomSheetState extends ConsumerState<AddEventBottomSheet> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 4,
            decoration: BoxDecoration(
              color: colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Add Events',
            style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('AI is analyzing your schedule...'),
                ],
              ),
            )
          else
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                _buildOption(
                  context,
                  icon: Icons.image_rounded,
                  label: 'Single Image',
                  onTap: () => _handleImageInput(isMultiple: false),
                  color: Colors.blue,
                ),
                _buildOption(
                  context,
                  icon: Icons.collections_rounded,
                  label: 'Multiple Images',
                  onTap: () => _handleImageInput(isMultiple: true),
                  color: Colors.purple,
                ),
                _buildOption(
                  context,
                  icon: Icons.auto_awesome_rounded,
                  label: 'AI Text Entry',
                  onTap: () => _handleTextEntry(),
                  color: Colors.amber,
                ),
                _buildOption(
                  context,
                  icon: Icons.edit_rounded,
                  label: 'Manual Entry',
                  onTap: () => _showManualEntry(context),
                  color: Colors.green,
                ),
              ],
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _handleImageInput({required bool isMultiple}) async {
    final source = await _showSourceDialog();
    if (source == null) return;

    final picker = ImagePicker();
    final List<XFile> images = [];
    
    if (isMultiple && source == ImageSource.gallery) {
      images.addAll(await picker.pickMultiImage());
    } else {
      final img = await picker.pickImage(source: source);
      if (img != null) images.add(img);
    }

    if (images.isEmpty) return;
    if (!mounted) return;

    setState(() => _isLoading = true);
    final aiService = ref.read(aiServiceProvider);
    if (aiService == null) {
      _showError('AI Service not configured. Please add API key in settings.');
      setState(() => _isLoading = false);
      return;
    }

    try {
      final List<ScheduleEvent> allParsed = [];
      for (final img in images) {
        final results = await aiService.extractScheduleFromImage(img);
        allParsed.addAll(results.map((json) => ScheduleEvent(
          id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
          date: json['date'] ?? '',
          time: json['time'] ?? '',
          dayOfWeek: json['dayOfWeek'] ?? '',
          theme: json['theme'] ?? '',
          location: json['location'] ?? '',
          fullDescription: json['fullDescription'] ?? '',
        )));
      }
      if (!mounted) return;
      widget.onAIAdd(allParsed);
      Navigator.pop(context);
    } catch (e) {
      if (mounted) _showError('Failed to parse image: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<ImageSource?> _showSourceDialog() async {
    return showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleTextEntry() async {
    final text = await showDialog<String>(
      context: context,
      builder: (context) => const AITextEntryDialog(),
    );

    if (text == null || text.isEmpty) return;

    setState(() => _isLoading = true);
    final aiService = ref.read(aiServiceProvider);
    if (aiService == null) {
      _showError('AI Service not configured.');
      setState(() => _isLoading = false);
      return;
    }

    try {
      final results = await aiService.extractScheduleFromText(text);
      final events = results.map((json) => ScheduleEvent(
        id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
        date: json['date'] ?? '',
        time: json['time'] ?? '',
        dayOfWeek: json['dayOfWeek'] ?? '',
        theme: json['theme'] ?? '',
        location: json['location'] ?? '',
        fullDescription: json['fullDescription'] ?? '',
      )).toList();
      if (!mounted) return;
      widget.onAIAdd(events);
      Navigator.pop(context);
    } catch (e) {
      if (mounted) _showError('Failed to parse text: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  Widget _buildOption(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap, required Color color}) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: color.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 12),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showManualEntry(BuildContext context) {
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ManualEntrySheet(onAdd: widget.onManualAdd),
    );
  }
}

class AITextEntryDialog extends StatefulWidget {
  const AITextEntryDialog({super.key});

  @override
  State<AITextEntryDialog> createState() => _AITextEntryDialogState();
}

class _AITextEntryDialogState extends State<AITextEntryDialog> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('AI Text Entry', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      content: TextField(
        controller: _controller,
        maxLines: 5,
        decoration: InputDecoration(
          hintText: 'Paste schedule text here...',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, _controller.text), child: const Text('Analyze')),
      ],
    );
  }
}

class ManualEntrySheet extends StatefulWidget {
  final Function(ScheduleEvent) onAdd;
  final ScheduleEvent? initialEvent;

  const ManualEntrySheet({super.key, required this.onAdd, this.initialEvent});

  @override
  State<ManualEntrySheet> createState() => _ManualEntrySheetState();
}

class _ManualEntrySheetState extends State<ManualEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _themeController;
  late final TextEditingController _locationController;
  late final TextEditingController _descController;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;

  @override
  void initState() {
    super.initState();
    final e = widget.initialEvent;
    _themeController = TextEditingController(text: e?.theme);
    _locationController = TextEditingController(text: e?.location);
    _descController = TextEditingController(text: e?.fullDescription);
    
    if (e != null && e.date.isNotEmpty) {
      final parts = e.date.split('/');
      if (parts.length == 3) {
        _selectedDate = DateTime(int.parse(parts[2]), int.parse(parts[0]), int.parse(parts[1]));
      } else {
        _selectedDate = DateTime.now();
      }
    } else {
      _selectedDate = DateTime.now();
    }
    _selectedTime = TimeOfDay.now(); // Simplified time parsing
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.initialEvent == null ? 'Manual Entry' : 'Edit Event',
                style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _themeController,
                decoration: InputDecoration(
                  labelText: 'Event Theme',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.title_rounded),
                ),
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 3650)),
                          lastDate: DateTime.now().add(const Duration(days: 3650)),
                        );
                        if (d != null) setState(() => _selectedDate = d);
                      },
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: Text('${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: _selectedTime,
                        );
                        if (t != null) setState(() => _selectedTime = t);
                      },
                      icon: const Icon(Icons.access_time_rounded),
                      label: Text(_selectedTime.format(context)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: 'Location',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.location_on_rounded),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.notes_rounded),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(widget.initialEvent == null ? 'Create Event' : 'Save Changes'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final dateStr = '${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}';
      final event = ScheduleEvent(
        id: widget.initialEvent?.id ?? 'evt_${DateTime.now().millisecondsSinceEpoch}',
        date: dateStr,
        time: _selectedTime.format(context),
        dayOfWeek: _dayOfWeekFromDate(_selectedDate),
        theme: _themeController.text,
        location: _locationController.text,
        fullDescription: _descController.text,
      );
      widget.onAdd(event);
      Navigator.pop(context);
    }
  }

  String _dayOfWeekFromDate(DateTime dt) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[dt.weekday - 1];
  }
}

class ExportableScheduleCard extends StatelessWidget {
  final String date;
  final List<ScheduleEvent> events;

  const ExportableScheduleCard({super.key, required this.date, required this.events});

  @override
  Widget build(BuildContext context) {
    final dayOfWeek = events.isNotEmpty ? events.first.dayOfWeek : '';

    return Container(
      width: 400,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade900,
            Colors.indigo.shade800,
          ],
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dayOfWeek.toUpperCase(),
                      style: GoogleFonts.poppins(
                        color: Colors.blue.shade200,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      date,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 28,
                      ),
                    ),
                  ],
                ),
                Icon(Icons.event_note_rounded, color: Colors.blue.shade200, size: 40),
              ],
            ),
            const SizedBox(height: 12),
            Container(height: 2, color: Colors.blue.shade400.withValues(alpha: 0.3)),
            const SizedBox(height: 32),
            ...events.map((e) => _buildEventRow(e)),
            const SizedBox(height: 40),
            Center(
              child: Text(
                'GENERATED BY SUPER APP SCHEDULER',
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventRow(ScheduleEvent event) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.shade400.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade400.withValues(alpha: 0.4)),
            ),
            child: Text(
              event.time,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.theme,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
                if (event.location.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on_outlined, color: Colors.white70, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          event.location,
                          style: GoogleFonts.inter(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                if (event.fullDescription.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      event.fullDescription,
                      style: GoogleFonts.inter(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
