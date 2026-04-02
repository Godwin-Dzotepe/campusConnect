import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class DatabaseService {
  final String? uid;
  DatabaseService({this.uid});

  // Collection references
  final CollectionReference _groupsCollection = FirebaseFirestore.instance.collection('groups');
  final CollectionReference _messagesCollection = FirebaseFirestore.instance.collection('messages');
  final CollectionReference _usersCollection = FirebaseFirestore.instance.collection('users');
  final CollectionReference _sessionsCollection = FirebaseFirestore.instance.collection('sessions');

  // Repair user data (ensure all fields exist)
  Future<void> repairUser() async {
    if (uid == null || uid!.isEmpty) return;
    
    try {
      final doc = await _usersCollection.doc(uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final updates = <String, dynamic>{};
        
        if (!data.containsKey('name')) updates['name'] = 'Student';
        if (!data.containsKey('school')) updates['school'] = '';
        if (!data.containsKey('department')) updates['department'] = '';
        if (!data.containsKey('year')) updates['year'] = 'Junior';
        if (!data.containsKey('interests')) updates['interests'] = '';
        if (!data.containsKey('gpa')) updates['gpa'] = '3.8';
        if (!data.containsKey('credits')) updates['credits'] = '0';
        if (!data.containsKey('streak')) updates['streak'] = '0';
        
        if (updates.isNotEmpty) {
          await _usersCollection.doc(uid).update(updates);
          debugPrint('DatabaseService: User $uid repaired with missing fields.');
        }
      }
    } catch (e) {
      debugPrint('DatabaseService: Error repairing user: $e');
    }
  }

  // Get sessions stream
  Stream<QuerySnapshot> get sessions {
    return _sessionsCollection.orderBy('timestamp').snapshots();
  }

  // Add a session (for testing/seeding)
  Future<void> addSession(String title, String month, String day, String time, String location, bool isVideoCall) async {
    try {
      await _sessionsCollection.add({
        'title': title,
        'month': month,
        'day': day,
        'time': time,
        'location': location,
        'isVideoCall': isVideoCall,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('DatabaseService: Error adding session: $e');
    }
  }

  // Create or Update user data
  Future<void> updateUserData(String name, String school, String department, String email, {String? profileImageUrl}) async {
    if (uid == null || uid!.isEmpty) {
      throw Exception('User ID is required to update user data');
    }
    
    try {
      await _usersCollection.doc(uid).set({
        'name': name,
        'school': school,
        'department': department,
        'email': email,
        'uid': uid,
        if (profileImageUrl != null) 'profileImageUrl': profileImageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      debugPrint('DatabaseService: User data updated successfully for uid: $uid');
    } catch (e) {
      debugPrint('DatabaseService: Error updating user data: $e');
      rethrow;
    }
  }

  // Update user profile with all fields
  Future<void> updateUserProfile({
    required String name,
    required String school,
    required String department,
    String? email,
    String? profileImageUrl,
    String? year,
    String? interests,
  }) async {
    if (uid == null || uid!.isEmpty) {
      throw Exception('User ID is required to update profile');
    }
    
    try {
      final data = <String, dynamic>{
        'name': name,
        'school': school,
        'department': department,
        'uid': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      if (email != null) data['email'] = email;
      if (profileImageUrl != null) data['profileImageUrl'] = profileImageUrl;
      if (year != null) data['year'] = year;
      if (interests != null) data['interests'] = interests;
      
      await _usersCollection.doc(uid).set(data, SetOptions(merge: true));
      debugPrint('DatabaseService: Profile updated successfully for uid: $uid');
    } catch (e) {
      debugPrint('DatabaseService: Error updating profile: $e');
      rethrow;
    }
  }

  // Get user data
  Future<DocumentSnapshot> getUserData() async {
    if (uid == null || uid!.isEmpty) {
      throw Exception('User ID is required to get user data');
    }
    
    try {
      final doc = await _usersCollection.doc(uid).get();
      debugPrint('DatabaseService: Got user data for uid: $uid, exists: ${doc.exists}');
      return doc;
    } catch (e) {
      debugPrint('DatabaseService: Error getting user data: $e');
      rethrow;
    }
  }

  // Create or Update group data
  Future<String> updateGroupData(String groupName, String description, String createdBy) async {
    try {
      final docRef = await _groupsCollection.add({
        'name': groupName,
        'description': description,
        'createdBy': createdBy,
        'createdAt': FieldValue.serverTimestamp(),
      });
      debugPrint('DatabaseService: Group created with id: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      debugPrint('DatabaseService: Error creating group: $e');
      rethrow;
    }
  }

  // Get groups stream
  Stream<QuerySnapshot> get groups {
    return _groupsCollection.snapshots();
  }

  // Send a message
  Future<void> sendMessage(String groupId, String message, String senderName, String senderUid) async {
    try {
      await _messagesCollection.add({
        'groupId': groupId,
        'message': message,
        'senderName': senderName,
        'senderUid': senderUid,
        'timestamp': FieldValue.serverTimestamp(),
      });
      debugPrint('DatabaseService: Message sent successfully');
    } catch (e) {
      debugPrint('DatabaseService: Error sending message: $e');
      rethrow;
    }
  }

  // Get messages for a specific group
  Stream<QuerySnapshot> getMessages(String groupId) {
    return _messagesCollection
        .where('groupId', isEqualTo: groupId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
  
  // Check if user exists
  Future<bool> userExists() async {
    if (uid == null || uid!.isEmpty) return false;
    
    try {
      final doc = await _usersCollection.doc(uid).get();
      return doc.exists;
    } catch (e) {
      debugPrint('DatabaseService: Error checking if user exists: $e');
      return false;
    }
  }
  
  // Create user if not exists
  Future<void> createUserIfNotExists(String name, String email) async {
    if (uid == null || uid!.isEmpty) return;
    
    try {
      final exists = await userExists();
      if (!exists) {
        await _usersCollection.doc(uid).set({
          'name': name,
          'email': email,
          'uid': uid,
          'school': '',
          'department': '',
          'createdAt': FieldValue.serverTimestamp(),
        });
        debugPrint('DatabaseService: Created new user document for uid: $uid');
      }
    } catch (e) {
      debugPrint('DatabaseService: Error creating user: $e');
      rethrow;
    }
  }
}
