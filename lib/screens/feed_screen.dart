import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final user = FirebaseAuth.instance.currentUser;
  final TextEditingController _postController = TextEditingController();

  Future<void> _createPost() async {
    if (_postController.text.trim().isEmpty) return;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance.collection('users').doc(user!.uid).get();
    final data = doc.data() as Map<String, dynamic>?;
    final universityKey = data?['universityKey'] ?? '';

    await FirebaseFirestore.instance.collection('posts').add({
      'content': _postController.text.trim(),
      'authorId': user!.uid,
      'authorName': data?['name'] ?? 'Student',
      'universityKey': universityKey,
      'createdAt': FieldValue.serverTimestamp(),
      'likes': [],
    });
    _postController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('School Feed'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _postController,
                    decoration: const InputDecoration(
                      hintText: "What's on your mind? (e.g. Who understands calculus?)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(16)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _createPost,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: StreamBuilder<DocumentSnapshot>(
              stream: user != null 
                  ? FirebaseFirestore.instance.collection('users').doc(user!.uid).snapshots()
                  : const Stream.empty(),
              builder: (context, userSnapshot) {
                if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
                  return const Center(child: CircularProgressIndicator());
                }
                final userData = (userSnapshot.data!.data() as Map<String, dynamic>?) ?? {};
                final myUniversityKey = userData['universityKey'] ?? '';

                if (myUniversityKey.isEmpty) {
                  return const Center(child: Text("Update your university in Profile to see your feed."));
                }

                return StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('posts')
                      .where('universityKey', isEqualTo: myUniversityKey)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return const Center(child: Text("Error loading feed"));
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    
                    final posts = snapshot.data!.docs.toList();
                    posts.sort((a, b) {
                      final aData = (a.data() as Map<String, dynamic>?) ?? {};
                      final bData = (b.data() as Map<String, dynamic>?) ?? {};
                      final aTime = aData['createdAt'] as Timestamp?;
                      final bTime = bData['createdAt'] as Timestamp?;
                      if (aTime == null && bTime == null) return 0;
                      if (aTime == null) return -1;
                      if (bTime == null) return 1;
                      return bTime.compareTo(aTime);
                    });

                    if (posts.isEmpty) {
                      return const Center(child: Text("No posts yet. Be the first to post!"));
                    }

                    return ListView.builder(
                      itemCount: posts.length,
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        final data = (post.data() as Map<String, dynamic>?) ?? {};
                        final likes = List<String>.from(data['likes'] ?? []);
                        final isLiked = user != null && likes.contains(user!.uid);

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['authorName'] ?? 'Student',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                Text(data['content'] ?? ''),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        if (user == null) return;
                                        if (isLiked) {
                                          post.reference.update({
                                            'likes': FieldValue.arrayRemove([user!.uid])
                                          });
                                        } else {
                                          post.reference.update({
                                            'likes': FieldValue.arrayUnion([user!.uid])
                                          });
                                        }
                                      },
                                      child: Row(
                                        children: [
                                          Icon(
                                            isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                                            size: 16,
                                            color: isLiked ? Colors.blue : null,
                                          ),
                                          const SizedBox(width: 4),
                                          Text('${likes.length} Likes'),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    const Icon(Icons.comment_outlined, size: 16),
                                    const SizedBox(width: 4),
                                    const Text('Comment'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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
