import 'package:campusconnect/services/database_service.dart';
import 'package:campusconnect/services/notification_service.dart';
import 'package:campusconnect/theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SessionDetailScreen extends StatefulWidget {
  const SessionDetailScreen({super.key});

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _meetingLinkController = TextEditingController();

  final List<String> _groupOptions = const [
    'Advanced Algorithms Team',
    'Intro to Psychology Study Hub',
    'Calculus II Survivors',
    'Create New Group...',
  ];

  String _selectedGroup = 'Advanced Algorithms Team';
  DateTime _selectedDateTime = DateTime.now().add(const Duration(hours: 1));
  bool _isVideoCall = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _meetingLinkController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (pickedTime == null) return;

    setState(() {
      _selectedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  String _monthAbbr(int month) {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  Future<void> _createSession() async {
    final user = FirebaseAuth.instance.currentUser;
    final title = _titleController.text.trim();
    final location = _locationController.text.trim();
    final meetingLink = _meetingLinkController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a session title.')),
      );
      return;
    }
    if (!_isVideoCall && location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a location for an in-person session.')),
      );
      return;
    }
    if (_isVideoCall && meetingLink.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a meeting link for a virtual session.')),
      );
      return;
    }
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You need to be logged in to create a session.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final month = _monthAbbr(_selectedDateTime.month);
      final day = _selectedDateTime.day.toString().padLeft(2, '0');
      final time = MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay.fromDateTime(_selectedDateTime),
        alwaysUse24HourFormat: false,
      );
      final finalLocation = _isVideoCall ? 'Virtual' : location;

      await DatabaseService(uid: user.uid).addSession(
        title,
        month,
        day,
        time,
        finalLocation,
        _isVideoCall,
        meetingUrl: _isVideoCall ? meetingLink : null,
      );

      // Schedule a 15-minute heads-up notification if session is in the future
      final reminderTime = _selectedDateTime.subtract(const Duration(minutes: 15));
      if (reminderTime.isAfter(DateTime.now())) {
        await NotificationService.instance.scheduleSessionReminder(
          id: (title.hashCode ^ _selectedDateTime.millisecondsSinceEpoch).abs() % 0x7FFFFFFF,
          title: 'Session Starting Soon',
          body: '"$title" starts in 15 minutes at $finalLocation',
          scheduledAt: reminderTime,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Study session created successfully.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create session: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${_monthAbbr(_selectedDateTime.month)} ${_selectedDateTime.day}, ${_selectedDateTime.year}';
    final timeText = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(_selectedDateTime),
      alwaysUse24HourFormat: false,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Study Session'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Session Title',
              style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.slate600),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: 'e.g., CS101 Final Review'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Study Group',
              style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.slate600),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _selectedGroup,
              items: _groupOptions
                  .map((item) => DropdownMenuItem<String>(value: item, child: Text(item)))
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _selectedGroup = value);
              },
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.backgroundLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.slate200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Date & Time',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text('$dateText at $timeText'),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _pickDateTime,
                    icon: const Icon(Icons.calendar_today),
                    label: const Text('Pick Date & Time'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Location Type',
              style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.slate600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Physical'),
                  avatar: const Icon(Icons.location_on_outlined, size: 18),
                  selected: !_isVideoCall,
                  onSelected: (_) => setState(() => _isVideoCall = false),
                ),
                const SizedBox(width: 10),
                ChoiceChip(
                  label: const Text('Virtual'),
                  avatar: const Icon(Icons.videocam_outlined, size: 18),
                  selected: _isVideoCall,
                  onSelected: (_) => setState(() => _isVideoCall = true),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isVideoCall)
              TextFormField(
                controller: _meetingLinkController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.link_rounded),
                  hintText: 'e.g. https://meet.google.com/abc-defg-hij',
                  labelText: 'Meeting Link',
                ),
              )
            else
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.apartment),
                  hintText: 'Library Floor 2, Room 204',
                  labelText: 'Location',
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _createSession,
              icon: _isSaving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.send),
              label: Text(_isSaving ? 'Creating...' : 'Create Study Session'),
            ),
          ),
        ),
      ),
    );
  }
}
