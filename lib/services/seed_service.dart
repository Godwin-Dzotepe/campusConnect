import 'package:flutter/foundation.dart';
import 'package:campusconnect/services/mysql_service.dart';

class SeedService {
  static Future<void> seedInitialDataIfEmpty(String uid) async {
    final mysqlService = MySqlService(uid: uid);
    
    try {
      final sessions = await mysqlService.getSessions();
      if (sessions.isEmpty) {
        debugPrint('Seeding initial sessions data...');
        await mysqlService.addSession({
          'title': 'Data Structures Review',
          'month': 'Oct',
          'day': '24',
          'time': '4:00 PM - 5:30 PM',
          'location': 'Engineering Hall',
          'isVideoCall': false,
        });
      }

      final groups = await mysqlService.getGroups();
      if (groups.isEmpty) {
        debugPrint('Seeding initial groups data...');
        await mysqlService.createGroup({
          'name': 'Computer Science 101',
          'description': 'Intro CS study group',
          'topic': 'CS',
        });
      }
    } catch (e) {
      debugPrint('SeedService error: $e');
    }
  }
}
