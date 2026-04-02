import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:campusconnect/services/database_service.dart';

class SeedService {
  static Future<void> seedInitialDataIfEmpty(String uid) async {
    final dbService = DatabaseService(uid: uid);
    
    try {
      // Seed Sessions if empty
      final sessionsSnapshot = await FirebaseFirestore.instance.collection('sessions').limit(1).get();
      if (sessionsSnapshot.docs.isEmpty) {
        debugPrint('Seeding initial sessions data...');
        await dbService.addSession('Data Structures Review', 'Oct', '24', '4:00 PM - 5:30 PM', 'Engineering Hall', false);
        await dbService.addSession('Intro to Psychology', 'Oct', '25', 'Library, Room 302', 'Library', false);
        await dbService.addSession('Mobile App Lab', 'Oct', '26', '6:00 PM - 7:30 PM', 'Virtual', true);
      }
      
      // Seed Partners if empty
      final partnersSnapshot = await FirebaseFirestore.instance.collection('partners').limit(1).get();
      if (partnersSnapshot.docs.isEmpty) {
        debugPrint('Seeding initial partners data...');
        await FirebaseFirestore.instance.collection('partners').add({
          'name': 'Sarah Jenkins', 
          'match': '98% Match · CS Major', 
          'url': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&q=80&w=200', 
          'isPrimary': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
        await FirebaseFirestore.instance.collection('partners').add({
          'name': 'Marcus Chen', 
          'match': '92% Match · Design', 
          'url': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=200', 
          'isPrimary': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
        await FirebaseFirestore.instance.collection('partners').add({
          'name': 'Elena Rodriguez', 
          'match': '89% Match · Math', 
          'url': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?auto=format&fit=crop&q=80&w=200', 
          'isPrimary': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      
      // Seed Groups if empty
      final groupsSnapshot = await FirebaseFirestore.instance.collection('groups').limit(1).get();
      if (groupsSnapshot.docs.isEmpty) {
        debugPrint('Seeding initial groups data...');
        await dbService.updateGroupData('Computer Science 101', 'Introductory computer science course study group', uid);
        await dbService.updateGroupData('Art History', 'Renaissance art discussion and exam prep', uid);
      }
    } catch (e) {
      debugPrint('SeedService: Error seeding data: $e');
    }
  }
}
