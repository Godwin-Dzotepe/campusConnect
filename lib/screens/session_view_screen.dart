import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:campusconnect/theme.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:campusconnect/services/notification_service.dart';

class SessionViewScreen extends StatelessWidget {
  const SessionViewScreen({
    super.key,
    this.sessionId,
    required this.title,
    required this.month,
    required this.day,
    required this.time,
    required this.location,
    required this.isVideoCall,
    this.meetingUrl,
  });

  final String? sessionId;
  final String title;
  final String month;
  final String day;
  final String time;
  final String location;
  final bool isVideoCall;
  final String? meetingUrl;

  static const Map<String, int> _monthMap = {
    'jan': 1,
    'january': 1,
    'feb': 2,
    'february': 2,
    'mar': 3,
    'march': 3,
    'apr': 4,
    'april': 4,
    'may': 5,
    'jun': 6,
    'june': 6,
    'jul': 7,
    'july': 7,
    'aug': 8,
    'august': 8,
    'sep': 9,
    'sept': 9,
    'september': 9,
    'oct': 10,
    'october': 10,
    'nov': 11,
    'november': 11,
    'dec': 12,
    'december': 12,
  };

  String get _sessionSummary => '$title\n$month $day\n$time\n${isVideoCall ? 'Virtual session${(meetingUrl ?? '').trim().isNotEmpty ? ': ${(meetingUrl ?? '').trim()}' : ''}' : 'Location: $location'}';

  Uri? _parseMeetingUri() {
    final candidates = <String?>[meetingUrl, location];
    for (final raw in candidates) {
      final value = (raw ?? '').trim();
      if (value.isEmpty) continue;
      final normalized = value.startsWith('http://') || value.startsWith('https://') ? value : 'https://$value';
      final uri = Uri.tryParse(normalized);
      if (uri != null && uri.hasScheme && uri.host.isNotEmpty) {
        return uri;
      }
    }
    return null;
  }

  Future<void> _handlePrimaryAction(BuildContext context) async {
    if (isVideoCall) {
      final uri = _parseMeetingUri();
      if (uri == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No valid meeting link set for this session.')),
        );
        return;
      }
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open meeting link.')),
        );
      }
      return;
    }

    final trimmedLocation = location.trim();
    if (trimmedLocation.isEmpty || trimmedLocation.toLowerCase() == 'tba') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No location details available yet.')),
      );
      return;
    }

    final encoded = Uri.encodeComponent(trimmedLocation);
    final mapUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encoded');
    final launched = await launchUrl(mapUri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open map location.')),
      );
    }
  }

  DateTime? _parseSessionDateTime() {
    final monthNum = _monthMap[month.trim().toLowerCase()];
    final dayNum = int.tryParse(day.trim());
    if (monthNum == null || dayNum == null) return null;

    final primaryTime = time.split('-').first.trim();
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*([AP]M)$', caseSensitive: false).firstMatch(primaryTime);
    if (match == null) return null;

    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final meridiem = match.group(3)!.toUpperCase();
    if (meridiem == 'PM' && hour != 12) hour += 12;
    if (meridiem == 'AM' && hour == 12) hour = 0;

    final now = DateTime.now();
    var sessionDateTime = DateTime(now.year, monthNum, dayNum, hour, minute);
    if (sessionDateTime.isBefore(now.subtract(const Duration(hours: 1)))) {
      sessionDateTime = DateTime(now.year + 1, monthNum, dayNum, hour, minute);
    }
    return sessionDateTime;
  }

  Future<int?> _pickReminderLeadTime(BuildContext context) async {
    const leadTimes = [5, 15, 30, 60];
    return showModalBottomSheet<int>(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              const Text(
                'Reminder time',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (final minutes in leadTimes)
                ListTile(
                  leading: const Icon(Icons.alarm_rounded),
                  title: Text('$minutes minutes before'),
                  onTap: () => Navigator.pop(sheetContext, minutes),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<bool> _confirmAppleNotificationPrompt(BuildContext context) async {
    if (kIsWeb) return true;
    final isApple = defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS;
    if (!isApple) return true;

    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Enable notifications'),
          content: const Text(
            'CampusConnect needs notification permission to remind you before this session. '
            'You can change this later in system settings.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );

    return proceed ?? false;
  }

  Future<void> _scheduleReminder(BuildContext context, {required int leadMinutes}) async {
    final parsed = _parseSessionDateTime();
    DateTime scheduleFor;
    String note;

    if (parsed == null) {
      scheduleFor = DateTime.now().add(const Duration(minutes: 1));
      note = 'Time format unavailable. Reminder set for 1 minute from now.';
    } else {
      final intendedReminderTime = parsed.subtract(Duration(minutes: leadMinutes));
      final oneMinuteFromNow = DateTime.now().add(const Duration(minutes: 1));
      scheduleFor = intendedReminderTime.isAfter(oneMinuteFromNow) ? intendedReminderTime : oneMinuteFromNow;
      final formatted = MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(scheduleFor));
      note = scheduleFor == oneMinuteFromNow
          ? 'Session is near. Reminder set for about 1 minute from now.'
          : 'Reminder scheduled for $formatted ($leadMinutes minutes before).';
    }

    final reminderId = (sessionId ?? '$title|$month|$day|$time').hashCode.abs() % 2147483647;
    final success = await NotificationService.instance.scheduleSessionReminder(
      id: reminderId,
      title: 'Upcoming Session: $title',
      body: isVideoCall ? 'Starts soon. Tap to join your virtual session.' : 'Starts soon at $location.',
      scheduledAt: scheduleFor,
    );

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? note : 'Could not set reminder. Please enable notifications in settings.')),
    );
  }

  Future<void> _startReminderFlow(BuildContext context) async {
    final leadMinutes = await _pickReminderLeadTime(context);
    if (leadMinutes == null || !context.mounted) return;

    final proceed = await _confirmAppleNotificationPrompt(context);
    if (!proceed || !context.mounted) return;

    await _scheduleReminder(context, leadMinutes: leadMinutes);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? AppTheme.slate800 : AppTheme.slate100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded, size: 18, color: AppTheme.primary),
                    const SizedBox(width: 8),
                    Text('$month $day', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded, size: 18, color: AppTheme.primary),
                    const SizedBox(width: 8),
                    Expanded(child: Text(time)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      isVideoCall ? Icons.videocam_rounded : Icons.location_on_rounded,
                      size: 18,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(isVideoCall ? 'Virtual Session' : location),
                    ),
                  ],
                ),
                if (sessionId != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Session ID: $sessionId',
                    style: const TextStyle(fontSize: 11, color: AppTheme.slate500),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildActionTile(
            context,
            icon: isVideoCall ? Icons.video_call_rounded : Icons.map_rounded,
            title: isVideoCall ? 'Join Session' : 'Open Location',
            subtitle: isVideoCall ? 'Start or join the meeting room' : 'Open location details',
            onTap: () => _handlePrimaryAction(context),
          ),
          _buildActionTile(
            context,
            icon: Icons.notifications_active_rounded,
            title: 'Set Reminder',
            subtitle: 'Get notified before this session starts',
            onTap: () => _startReminderFlow(context),
          ),
          _buildActionTile(
            context,
            icon: Icons.copy_rounded,
            title: 'Copy Session Details',
            subtitle: 'Copy details to clipboard for easy sharing',
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: _sessionSummary));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Session details copied.')),
              );
            },
          ),
          _buildActionTile(
            context,
            icon: Icons.edit_calendar_rounded,
            title: 'Schedule Another Session',
            subtitle: 'Create a new upcoming session',
            onTap: () => Navigator.pushNamed(context, '/schedule'),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppTheme.slate800 : AppTheme.slate100),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          height: 38,
          width: 38,
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
