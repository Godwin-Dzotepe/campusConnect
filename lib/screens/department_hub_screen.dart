import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:campusconnect/screens/chat_screen.dart';
import 'package:campusconnect/screens/direct_chat_screen.dart';
import 'package:campusconnect/services/database_service.dart';
import 'package:campusconnect/theme.dart';

class DepartmentHubScreen extends StatelessWidget {
  const DepartmentHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Please login first.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Department Hub'),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/create-group'),
            icon: const Icon(Icons.group_add_outlined),
            tooltip: 'Create Group',
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(currentUser.uid).snapshots(),
        builder: (context, meSnapshot) {
          if (!meSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!meSnapshot.data!.exists) {
            return const Center(child: Text('Profile not found.'));
          }

          final me = meSnapshot.data!.data() as Map<String, dynamic>;
          final department = (me['department'] ?? '').toString();
          final departmentKey = (me['departmentKey'] ?? '').toString();
          final myUniversityKey = (me['universityKey'] ?? '').toString();

          if (department.isEmpty || departmentKey.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.school_outlined, size: 44),
                    const SizedBox(height: 12),
                    const Text(
                      'Complete your profile with department and university first.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/profile'),
                      child: const Text('Go to Profile'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _DepartmentHeader(department: department),
              const SizedBox(height: 18),
              Text('Students from Other Universities', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .where('departmentKey', isEqualTo: departmentKey)
                    .snapshots(),
                builder: (context, peersSnapshot) {
                  if (!peersSnapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final all = peersSnapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final isMe = doc.id == currentUser.uid;
                    final uni = (data['universityKey'] ?? '').toString();
                    return !isMe && uni.isNotEmpty && uni != myUniversityKey;
                  }).toList();

                  if (all.isEmpty) {
                    return _EmptyCard(
                      message: 'No cross-university students found yet for $department.',
                    );
                  }

                  return Column(
                    children: all.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return _PeerCard(
                        peerUid: doc.id,
                        peerName: (data['name'] ?? 'Student').toString(),
                        university: (data['school'] ?? 'Unknown University').toString(),
                        interests: (data['interests'] ?? '').toString(),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 22),
              Text('Department Groups', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              StreamBuilder<QuerySnapshot>(
                stream: DatabaseService(uid: currentUser.uid).getGroupsForDepartment(departmentKey),
                builder: (context, groupsSnapshot) {
                  if (!groupsSnapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final groups = groupsSnapshot.data!.docs;
                  if (groups.isEmpty) {
                    return _EmptyCard(
                      message: 'No groups yet. Create the first group for your department.',
                    );
                  }

                  return Column(
                    children: groups.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return _GroupCard(
                        groupId: doc.id,
                        name: (data['name'] ?? 'Study Group').toString(),
                        topic: (data['topic'] ?? 'General').toString(),
                        university: (data['createdByUniversity'] ?? 'Unknown University').toString(),
                        members: (data['memberCount'] ?? 0).toString(),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DepartmentHeader extends StatelessWidget {
  const _DepartmentHeader({required this.department});
  final String department;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          colors: [AppTheme.gradientStart, AppTheme.gradientMiddle],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('You are connected by department', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            department,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _PeerCard extends StatelessWidget {
  const _PeerCard({
    required this.peerUid,
    required this.peerName,
    required this.university,
    required this.interests,
  });

  final String peerUid;
  final String peerName;
  final String university;
  final String interests;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.slate200.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppTheme.primary.withValues(alpha: 0.14),
            child: Text(
              peerName.isNotEmpty ? peerName[0].toUpperCase() : 'S',
              style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(peerName, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(
                  university,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppTheme.slate500),
                ),
                if (interests.isNotEmpty)
                  Text(
                    interests,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppTheme.slate400),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              if (user == null) return;
              final meDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
              final me = meDoc.data() ?? {};
              final meName = (me['name'] ?? user.displayName ?? user.email ?? 'Student').toString();
              final chatId = await DatabaseService(uid: user.uid).getOrCreateDirectChat(
                otherUid: peerUid,
                currentName: meName,
                otherName: peerName,
              );
              if (!context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DirectChatScreen(
                    chatId: chatId,
                    otherUid: peerUid,
                    otherName: peerName,
                  ),
                ),
              );
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Message'),
          ),
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.groupId,
    required this.name,
    required this.topic,
    required this.university,
    required this.members,
  });

  final String groupId;
  final String name;
  final String topic;
  final String university;
  final String members;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.slate200.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.groups_rounded, color: AppTheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  '$topic • $members members',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppTheme.slate500),
                ),
                Text(
                  university,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppTheme.slate400),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(groupId: groupId, groupName: name),
                ),
              );
            },
            child: const Text('Open'),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppTheme.slate100.withValues(alpha: 0.6),
      ),
      child: Text(message),
    );
  }
}

