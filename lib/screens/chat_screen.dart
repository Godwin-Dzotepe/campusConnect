import 'package:flutter/material.dart';
import 'package:campusconnect/theme.dart';
import 'package:campusconnect/services/database_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final DatabaseService _db = DatabaseService();
  final User? _user = FirebaseAuth.instance.currentUser;
  
  // For demo purposes, we'll use a fixed group ID. 
  // In a real app, this would be passed via constructor or route.
  final String _groupId = 'cs101_study_group';

  void _sendMessage() async {
    if (_messageController.text.isNotEmpty && _user != null) {
      await _db.sendMessage(
        _groupId,
        _messageController.text,
        _user!.email ?? 'Anonymous',
        _user!.uid,
      );
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('CS101 Study Group', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                const Text('12 members online', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // Online Members List (Static for UI)
          SizedBox(
            height: 100,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                _buildAvatar('You', 'https://lh3.googleusercontent.com/aida-public/AB6AXuBfzNRmDCJILwLA-ttS3KkgyQeRhDTWe3si38OHFPMwjmcl8jUaWrqMFW9XpBGgXNKyKkaGOGOZhDV7sgzUT1qxUEgkZo2gkhHVx9qJlFOan0pzuOMSTQ1cg90k-WK-nmVjerRHO4r7pdO68noPPYpmOHPQQjT85Lajx4CyD8XYlta9z3vQlVBchUzgj-7Sgh6rJi0S4o5iL5FNHxXwWr2YxXE42OJ0GgENLjiRFGPeL1mmILkIfNNMXINquTOA1dHGX5eT4bsf_C4', true),
                _buildAvatar('Alex', 'https://lh3.googleusercontent.com/aida-public/AB6AXuD4Ow_ZSZSX79_f_9JHu1j4WptojZUNx-ua1YxSXYA_0ZbS4jKxejXj3dl9iYlaFzzijDgZt6YuUwesJFuvv5AKrQHIyuJHIk60ClU0sstWeDG7148DJsz5aHXp8BnUZ3_GB4hqK0AiAORLDfUlXps6dzBlTSXegqabeJtcHoQ3MtE0w-UvMU60mui6-XLPA1611LmKfbJFWzmeEOKe024YF6q3V4ftTODYjjP_0VSRDT4NYEr7WpL7BF-3vb9Dbpv17AZHyzKt7CM', true),
                _buildAvatar('Jordan', 'https://lh3.googleusercontent.com/aida-public/AB6AXuAdPXk-QXkEjUL1IF-EiMzhm1yMsqiV5C_-YNaT1IZsZicBZNPmTpk80oTNIP3ej05jYCCTCPeM0xGEObrcJSopCCaUAPFR8Ii5qO6wUVIWokRQvvYUYE1WZSYtxt43QxWHCMGUtuaNscJjA-6af7WVOEByVNOVYiBX_MdJ-R9RVXwUXI0-ASMUqeZByphKUkkLnLB1XR6xlgLhLS7GVKraq05F1tgllIEbLObMJpCzAbnTPsEUmPCl9O7qTwJ_gzW72XHavn79iFY', true),
                _buildAvatar('Taylor', 'https://lh3.googleusercontent.com/aida-public/AB6AXuD_hHRAjJCdpTRS5HKlcNmuq2_HoG_Sfgtp5HsBy0c0tQGbk36Bkb4mW997Okl9g36-MzeKFFh3Wj-JGynHJqvPaszHWsT1Gff0a2anlwdiS0yY9bEa-5ZpLFlO2PMBK6rBQtwom5gBaZ_GjD3hz_dOmAjH3eMwWpznQ6kG8pN1Nz-ZyP4e2SjHeSKXpIxara_rUT49XIRmfXyxlebtsX23D7viluzDcfvKgLSDXza78Acxme8ytGGkLeVd8obE94q2Zeosvjbh6LU', false),
                _buildAvatar('Morgan', 'https://lh3.googleusercontent.com/aida-public/AB6AXuDnGkSu8HdXh2vc6xOXMAmr0jXupHD6T0YCzg1Cs7X6J71rk9Luj7BY2XmAdYDd9JjowsiCK7wpPpGW-60D1X_Z_8Isp5gYzYXyUePI_vdEOZ8V1l5eX7jkkOt0XnHsf6GhkpsDt35jy7BbUMz2SIcnGaVwirxbFXzLmlghp9FcQrw2blplgh_CpK6nsnxxv-dnczS4y5MlTiXhXupSpWoA_ykv9-CRTD46P9xpK4CWKNnchUHRJyGgXyMuKjwRdGxljxAa1iZ-kvk', true),
              ],
            ),
          ),
          const Divider(height: 1),

          // Messages
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _db.getMessages(_groupId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Something went wrong'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data?.docs ?? [];

                if (messages.isEmpty) {
                  return const Center(child: Text('No messages yet. Start the conversation!'));
                }

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data = messages[index].data() as Map<String, dynamic>;
                    final isMe = data['senderUid'] == _user?.uid;
                    final timestamp = data['timestamp'] as Timestamp?;
                    final timeStr = timestamp != null 
                        ? "${timestamp.toDate().hour}:${timestamp.toDate().minute.toString().padLeft(2, '0')}"
                        : "Sending...";

                    return _buildMessage(
                      name: data['senderName'] ?? 'Unknown',
                      message: data['message'] ?? '',
                      time: timeStr,
                      avatarUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuBfzNRmDCJILwLA-ttS3KkgyQeRhDTWe3si38OHFPMwjmcl8jUaWrqMFW9XpBGgXNKyKkaGOGOZhDV7sgzUT1qxUEgkZo2gkhHVx9qJlFOan0pzuOMSTQ1cg90k-WK-nmVjerRHO4r7pdO68noPPYpmOHPQQjT85Lajx4CyD8XYlta9z3vQlVBchUzgj-7Sgh6rJi0S4o5iL5FNHxXwWr2YxXE42OJ0GgENLjiRFGPeL1mmILkIfNNMXINquTOA1dHGX5eT4bsf_C4', // Placeholder
                      isMe: isMe,
                    );
                  },
                );
              },
            ),
          ),

          // Input Area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () {}),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppTheme.backgroundLight,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: TextField(
                          controller: _messageController,
                          decoration: const InputDecoration(
                            hintText: 'Type a message...',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                          onSubmitted: (val) => _sendMessage(),
                        ),
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.sentiment_satisfied_alt), onPressed: () {}),
                    Container(
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed: _sendMessage,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildQuickAction(Icons.image, 'GALLERY'),
                    _buildQuickAction(Icons.attach_file, 'FILE'),
                    _buildQuickAction(Icons.mic, 'VOICE'),
                    _buildQuickAction(Icons.location_on, 'LOCATION'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String name, String url, bool isOnline) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: isOnline ? AppTheme.primary : Colors.transparent, width: 2),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: CircleAvatar(
                    backgroundImage: NetworkImage(url),
                  ),
                ),
              ),
               if (isOnline)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(name, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildMessage({required String name, required String message, required String time, required String avatarUrl, required bool isMe}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            CircleAvatar(backgroundImage: NetworkImage(avatarUrl), radius: 16),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!isMe) Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 4),
                  child: Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isMe ? AppTheme.primary : AppTheme.backgroundLight,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
                      bottomRight: isMe ? Radius.zero : const Radius.circular(16),
                    ),
                  ),
                  child: Text(
                    message,
                    style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
                  child: Text(time, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                ),
              ],
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 8),
            CircleAvatar(backgroundImage: NetworkImage(avatarUrl), radius: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label) {
    return TextButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
      style: TextButton.styleFrom(foregroundColor: Colors.grey),
    );
  }
}
