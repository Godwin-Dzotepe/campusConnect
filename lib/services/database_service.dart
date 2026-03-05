import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final String? uid;
  DatabaseService({this.uid});

  // Collection references
  final CollectionReference _groupsCollection = FirebaseFirestore.instance.collection('groups');
  final CollectionReference _messagesCollection = FirebaseFirestore.instance.collection('messages');
  final CollectionReference _usersCollection = FirebaseFirestore.instance.collection('users');

  // Create or Update user data
  Future updateUserData(String name, String school, String department, String email) async {
    return await _usersCollection.doc(uid).set({
      'name': name,
      'school': school,
      'department': department,
      'email': email,
      'uid': uid,
    });
  }

  // Create or Update group data
  Future updateGroupData(String groupName, String description, String createdBy) async {
    return await _groupsCollection.doc().set({
      'name': groupName,
      'description': description,
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get groups stream
  Stream<QuerySnapshot> get groups {
    return _groupsCollection.snapshots();
  }

  // Send a message
  Future sendMessage(String groupId, String message, String senderName, String senderUid) async {
    return await _messagesCollection.add({
      'groupId': groupId,
      'message': message,
      'senderName': senderName,
      'senderUid': senderUid,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Get messages for a specific group
  Stream<QuerySnapshot> getMessages(String groupId) {
    return _messagesCollection
        .where('groupId', isEqualTo: groupId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
