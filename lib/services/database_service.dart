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
  final CollectionReference _directChatsCollection = FirebaseFirestore.instance.collection('direct_chats');
  final CollectionReference _directMessagesCollection = FirebaseFirestore.instance.collection('direct_messages');
  final CollectionReference _notificationsCollection = FirebaseFirestore.instance.collection('notifications');
  final CollectionReference _flashcardSetsCollection = FirebaseFirestore.instance.collection('flashcard_sets');

  static String normalizeKey(String input) {
    return input.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'_+'), '_').replaceAll(RegExp(r'^_|_$'), '');
  }

  static String extractEmailDomain(String email) {
    final atIndex = email.lastIndexOf('@');
    if (atIndex < 0 || atIndex == email.length - 1) return '';
    return email.substring(atIndex + 1).trim().toLowerCase();
  }

  static bool isLikelyUniversityEmail(String email) {
    final domain = extractEmailDomain(email);
    if (domain.isEmpty) return false;
    const blocked = {
      'gmail.com',
      'yahoo.com',
      'outlook.com',
      'hotmail.com',
      'icloud.com',
      'aol.com',
      'proton.me',
      'protonmail.com',
    };
    return !blocked.contains(domain);
  }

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
        if (!data.containsKey('university')) updates['university'] = data['school'] ?? '';
        if (!data.containsKey('universityKey')) updates['universityKey'] = normalizeKey((data['school'] ?? '').toString());
        if (!data.containsKey('department')) updates['department'] = '';
        if (!data.containsKey('departmentKey')) updates['departmentKey'] = normalizeKey((data['department'] ?? '').toString());
        if (!data.containsKey('emailDomain')) updates['emailDomain'] = extractEmailDomain((data['email'] ?? '').toString());
        if (!data.containsKey('isUniversityEmail')) updates['isUniversityEmail'] = isLikelyUniversityEmail((data['email'] ?? '').toString());
        if (!data.containsKey('year')) updates['year'] = 'Junior';
        if (!data.containsKey('interests')) updates['interests'] = '';
        if (!data.containsKey('bio')) updates['bio'] = '';
        if (!data.containsKey('skills')) updates['skills'] = '';
        if (!data.containsKey('lookingFor')) updates['lookingFor'] = '';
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
  Future<void> addSession(
    String title,
    String month,
    String day,
    String time,
    String location,
    bool isVideoCall, {
    String? meetingUrl,
  }) async {
    try {
      await _sessionsCollection.add({
        'title': title,
        'month': month,
        'day': day,
        'time': time,
        'location': location,
        'isVideoCall': isVideoCall,
        if (meetingUrl != null && meetingUrl.trim().isNotEmpty) 'meetingUrl': meetingUrl.trim(),
        'createdByUid': uid,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('DatabaseService: Error adding session: $e');
    }
  }

  // Create or Update user data
  Future<void> updateUserData(String name, String school, String department, String email, {String? profileImageUrl}) async {
    if (uid == null || uid!.isEmpty) {
      debugPrint('DatabaseService: Error - User ID is required to update user data');
      throw Exception('User ID is required to update user data');
    }
    
    try {
      debugPrint('DatabaseService: Updating user data for uid: $uid');
      await _usersCollection.doc(uid).set({
        'name': name,
        'school': school,
        'university': school,
        'universityKey': normalizeKey(school),
        'department': department,
        'departmentKey': normalizeKey(department),
        'email': email,
        'emailDomain': extractEmailDomain(email),
        'isUniversityEmail': isLikelyUniversityEmail(email),
        'uid': uid,
        'profileImageUrl': ?profileImageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      debugPrint('DatabaseService: User data updated successfully for uid: $uid');
    } catch (e) {
      debugPrint('DatabaseService: Error updating user data for $uid: $e');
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
    String? bio,
    String? skills,
    String? lookingFor,
  }) async {
    if (uid == null || uid!.isEmpty) {
      debugPrint('DatabaseService: Error - User ID is required to update profile');
      throw Exception('User ID is required to update profile');
    }
    
    try {
      debugPrint('DatabaseService: Starting updateUserProfile for uid: $uid');
      final data = <String, dynamic>{
        'name': name,
        'school': school,
        'university': school,
        'universityKey': normalizeKey(school),
        'department': department,
        'departmentKey': normalizeKey(department),
        'uid': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      if (email != null) {
        data['email'] = email;
        data['emailDomain'] = extractEmailDomain(email);
        data['isUniversityEmail'] = isLikelyUniversityEmail(email);
      }
      if (profileImageUrl != null) data['profileImageUrl'] = profileImageUrl;
      if (year != null) data['year'] = year;
      if (interests != null) data['interests'] = interests;
      if (bio != null) data['bio'] = bio;
      if (skills != null) data['skills'] = skills;
      if (lookingFor != null) data['lookingFor'] = lookingFor;
      
      debugPrint('DatabaseService: Writing to Firestore: $data');
      await _usersCollection.doc(uid).set(data, SetOptions(merge: true));
      debugPrint('DatabaseService: Profile updated successfully in Firestore for uid: $uid');
    } catch (e) {
      debugPrint('DatabaseService: Error updating profile for $uid: $e');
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
  Future<void> sendMessage(
    String groupId,
    String message,
    String senderName,
    String senderUid, {
    String messageType = 'text',
    String? mediaUrl,
    String? fileName,
  }) async {
    try {
      final normalizedType = messageType.trim().isEmpty ? 'text' : messageType.trim();
      final payload = <String, dynamic>{
        'groupId': groupId,
        'message': message,
        'senderName': senderName,
        'senderUid': senderUid,
        'messageType': normalizedType,
        if (mediaUrl != null && mediaUrl.trim().isNotEmpty) 'mediaUrl': mediaUrl.trim(),
        if (fileName != null && fileName.trim().isNotEmpty) 'fileName': fileName.trim(),
        // Use client timestamp for stable ordering while server timestamp resolves.
        'timestamp': Timestamp.now(),
        'serverTimestamp': FieldValue.serverTimestamp(),
      };
      await _messagesCollection.add(payload);
      // Notify group members, if available.
      final groupDoc = await _groupsCollection.doc(groupId).get();
      if (groupDoc.exists) {
        final data = groupDoc.data() as Map<String, dynamic>;
        final memberUids = List<String>.from((data['memberUids'] ?? <String>[]).whereType<String>());
        final messagePreview = normalizedType == 'text' ? message : 'sent a $normalizedType message';
        for (final memberUid in memberUids) {
          if (memberUid == senderUid) continue;
          await _notificationsCollection.add({
            'recipientUid': memberUid,
            'title': 'New group message',
            'body': '$senderName: $messagePreview',
            'type': 'group_message',
            'groupId': groupId,
            'isRead': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }
      debugPrint('DatabaseService: Message sent successfully');
    } catch (e) {
      final isRecoverableWebAssertion =
          kIsWeb &&
          e.toString().contains('FIRESTORE') &&
          e.toString().contains('INTERNAL ASSERTION FAILED');

      if (isRecoverableWebAssertion) {
        try {
          await FirebaseFirestore.instance.disableNetwork();
          await FirebaseFirestore.instance.enableNetwork();

          final normalizedType = messageType.trim().isEmpty ? 'text' : messageType.trim();
          final retryPayload = <String, dynamic>{
            'groupId': groupId,
            'message': message,
            'senderName': senderName,
            'senderUid': senderUid,
            'messageType': normalizedType,
            if (mediaUrl != null && mediaUrl.trim().isNotEmpty) 'mediaUrl': mediaUrl.trim(),
            if (fileName != null && fileName.trim().isNotEmpty) 'fileName': fileName.trim(),
            'timestamp': Timestamp.now(),
            'serverTimestamp': FieldValue.serverTimestamp(),
          };
          await _messagesCollection.add(retryPayload);
          debugPrint('DatabaseService: Message sent successfully after web recovery retry');
          return;
        } catch (_) {
          // Fall through to default logging and rethrow.
        }
      }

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
          'university': '',
          'universityKey': '',
          'department': '',
          'departmentKey': '',
          'emailDomain': extractEmailDomain(email),
          'isUniversityEmail': isLikelyUniversityEmail(email),
          'createdAt': FieldValue.serverTimestamp(),
        });
        debugPrint('DatabaseService: Created new user document for uid: $uid');
      }
    } catch (e) {
      debugPrint('DatabaseService: Error creating user: $e');
      rethrow;
    }
  }

  // Department-based group creation
  Future<String> createDepartmentGroup({
    required String name,
    required String description,
    required String topic,
    required String courseCode,
    required String privacy,
    required Map<String, dynamic> creator,
  }) async {
    final department = (creator['department'] ?? '').toString();
    final university = (creator['school'] ?? '').toString();
    final creatorName = (creator['name'] ?? 'Student').toString();

    final docRef = await _groupsCollection.add({
      'name': name,
      'description': description,
      'topic': topic,
      'courseCode': courseCode.toUpperCase(),
      'privacy': privacy,
      'department': department,
      'departmentKey': normalizeKey(department),
      'createdByUniversity': university,
      'createdByUniversityKey': normalizeKey(university),
      'createdByUid': uid,
      'createdByName': creatorName,
      'memberUids': [uid],
      'memberCount': 1,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  Stream<QuerySnapshot> getGroupsForDepartment(String departmentKey) {
    return _groupsCollection
        .where('departmentKey', isEqualTo: departmentKey)
        .snapshots();
  }

  Future<String> getOrCreateDirectChat({
    required String otherUid,
    required String currentName,
    required String otherName,
  }) async {
    if (uid == null || uid!.isEmpty) {
      throw Exception('User ID is required');
    }

    final ids = [uid!, otherUid]..sort();
    final chatId = ids.join('__');

    final docRef = _directChatsCollection.doc(chatId);
    final existing = await docRef.get();

    if (!existing.exists) {
      await docRef.set({
        'chatId': chatId,
        'participantUids': ids,
        'participantNames': {
          uid!: currentName,
          otherUid: otherName,
        },
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    return chatId;
  }

  Stream<QuerySnapshot> getDirectMessages(String chatId) {
    return _directMessagesCollection
        .where('chatId', isEqualTo: chatId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<void> sendDirectMessage({
    required String chatId,
    required String message,
    required String receiverUid,
    required String senderName,
  }) async {
    if (uid == null || uid!.isEmpty) {
      throw Exception('User ID is required');
    }

    await _directMessagesCollection.add({
      'chatId': chatId,
      'message': message,
      'senderUid': uid,
      'receiverUid': receiverUid,
      'senderName': senderName,
      'timestamp': FieldValue.serverTimestamp(),
    });

    await _notificationsCollection.add({
      'recipientUid': receiverUid,
      'title': 'New message',
      'body': '$senderName: $message',
      'type': 'direct_message',
      'chatId': chatId,
      'fromUid': uid,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _directChatsCollection.doc(chatId).set({
      'lastMessage': message,
      'lastMessageBy': uid,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<QuerySnapshot> getNotifications() {
    if (uid == null || uid!.isEmpty) {
      return const Stream.empty();
    }
    return _notificationsCollection
        .where('recipientUid', isEqualTo: uid)
        .snapshots();
  }

  Stream<int> getUnreadNotificationsCount() {
    if (uid == null || uid!.isEmpty) {
      return const Stream.empty();
    }
    return _notificationsCollection
        .where('recipientUid', isEqualTo: uid)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.size);
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _notificationsCollection.doc(notificationId).set({
      'isRead': true,
      'readAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> markAllNotificationsRead() async {
    if (uid == null || uid!.isEmpty) return;
    final snapshot = await _notificationsCollection
        .where('recipientUid', isEqualTo: uid)
        .where('isRead', isEqualTo: false)
        .get();
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snapshot.docs) {
      batch.set(doc.reference, {
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  Future<void> saveFlashcardSet(String topic, List<Map<String, String>> cards) async {
    if (uid == null || uid!.isEmpty) return;
    await _flashcardSetsCollection.add({
      'userId': uid,
      'topic': topic,
      'cards': cards,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getFlashcardSets() {
    if (uid == null || uid!.isEmpty) return const Stream.empty();
    return _flashcardSetsCollection
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> deleteFlashcardSet(String setId) async {
    await _flashcardSetsCollection.doc(setId).delete();
  }

  Stream<QuerySnapshot> getResources(String groupId) {
    return _groupsCollection
        .doc(groupId)
        .collection('resources')
        .orderBy('uploadedAt', descending: true)
        .snapshots();
  }

  Future<void> uploadResource({
    required String groupId,
    required String title,
    required String fileName,
    required String fileType,
    required String fileUrl,
    required String uploadedBy,
  }) async {
    await _groupsCollection.doc(groupId).collection('resources').add({
      'title': title,
      'fileName': fileName,
      'fileType': fileType,
      'fileUrl': fileUrl,
      'uploadedBy': uploadedBy,
      'uploadedByUid': uid,
      'uploadedAt': FieldValue.serverTimestamp(),
    });
  }
}
