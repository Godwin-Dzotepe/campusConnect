import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:campusconnect/screens/direct_chat_screen.dart';
import 'package:campusconnect/services/database_service.dart';
import 'package:campusconnect/theme.dart';

class StudentSearchScreen extends StatefulWidget {
  const StudentSearchScreen({super.key});

  @override
  State<StudentSearchScreen> createState() => _StudentSearchScreenState();
}

class _StudentSearchScreenState extends State<StudentSearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return const Scaffold(body: Center(child: Text('Please login first.')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Search Students')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: TextField(
              controller: _controller,
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search by name, department, university, or interests',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users').limit(200).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs.where((doc) {
                  if (doc.id == currentUser.uid) return false;
                  final data = doc.data() as Map<String, dynamic>;
                  if (_query.isEmpty) return true;
                  final haystack = [
                    data['name'],
                    data['department'],
                    data['school'],
                    data['interests'],
                  ].map((e) => (e ?? '').toString().toLowerCase()).join(' | ');
                  return haystack.contains(_query);
                }).toList();

                if (docs.isEmpty) {
                  return const Center(child: Text('No students found.'));
                }

                return ListView.separated(
                  itemCount: docs.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final name = (data['name'] ?? 'Student').toString();
                    final dept = (data['department'] ?? 'Unknown Dept').toString();
                    final school = (data['school'] ?? 'Unknown University').toString();
                    final interests = (data['interests'] ?? '').toString();

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'S',
                          style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.primary),
                        ),
                      ),
                      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('$dept • $school${interests.isNotEmpty ? '\n$interests' : ''}'),
                      isThreeLine: interests.isNotEmpty,
                      trailing: TextButton(
                        onPressed: () async {
                          final meDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
                          final me = meDoc.data() ?? {};
                          final myName = (me['name'] ?? currentUser.displayName ?? currentUser.email ?? 'Student').toString();
                          final chatId = await DatabaseService(uid: currentUser.uid).getOrCreateDirectChat(
                            otherUid: doc.id,
                            currentName: myName,
                            otherName: name,
                          );
                          if (!context.mounted) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DirectChatScreen(
                                chatId: chatId,
                                otherUid: doc.id,
                                otherName: name,
                              ),
                            ),
                          );
                        },
                        child: const Text('Chat'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
