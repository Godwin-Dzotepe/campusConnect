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
  final String _groupId = 'cs101_study_group';

  final List<Map<String, dynamic>> _onlineMembers = [
    {'name': 'You', 'url': 'https://lh3.googleusercontent.com/aida-public/AB6AXuBfzNRmDCJILwLA-ttS3KkgyQeRhDTWe3si38OHFPMwjmcl8jUaWrqMFW9XpBGgXNKyKkaGOGOZhDV7sgzUT1qxUEgkZo2gkhHVx9qJlFOan0pzuOMSTQ1cg90k-WK-nmVjerRHO4r7pdO68noPPYpmOHPQQjT85Lajx4CyD8XYlta9z3vQlVBchUzgj-7Sgh6rJi0S4o5iL5FNHxXwWr2YxXE42OJ0GgENLjiRFGPeL1mmILkIfNNMXINquTOA1dHGX5eT4bsf_C4', 'isOnline': true, 'isMe': true},
    {'name': 'Alex', 'url': 'https://lh3.googleusercontent.com/aida-public/AB6AXuD4Ow_ZSZSX79_f_9JHu1j4WptojZUNx-ua1YxSXYA_0ZbS4jKxejXj3dl9iYlaFzzijDgZt6YuUwesJFuvv5AKrQHIyuJHIk60ClU0sstWeDG7148DJsz5aHXp8BnUZ3_GB4hqK0AiAORLDfUlXps6dzBlTSXegqabeJtcHoQ3MtE0w-UvMU60mui6-XLPA1611LmKfbJFWzmeEOKe024YF6q3V4ftTODYjjP_0VSRDT4NYEr7WpL7BF-3vb9Dbpv17AZHyzKt7CM', 'isOnline': true},
    {'name': 'Jordan', 'url': 'https://lh3.googleusercontent.com/aida-public/AB6AXuAdPXk-QXkEjUL1IF-EiMzhm1yMsqiV5C_-YNaT1IZsZicBZNPmTpk80oTNIP3ej05jYCCTCPeM0xGEObrcJSopCCaUAPFR8Ii5qO6wUVIWokRQvvYUYE1WZSYtxt43QxWHCMGUtuaNscJjA-6af7WVOEByVNOVYiBX_MdJ-R9RVXwUXI0-ASMUqeZByphKUkkLnLB1XR6xlgLhLS7GVKraq05F1tgllIEbLObMJpCzAbnTPsEUmPCl9O7qTwJ_gzW72XHavn79iFY', 'isOnline': true},
    {'name': 'Taylor', 'url': 'https://lh3.googleusercontent.com/aida-public/AB6AXuD_hHRAjJCdpTRS5HKlcNmuq2_HoG_Sfgtp5HsBy0c0tQGbk36Bkb4mW997Okl9g36-MzeKFFh3Wj-JGynHJqvPaszHWsT1Gff0a2anlwdiS0yY9bEa-5ZpLFlO2PMBK6rBQtwom5gBaZ_GjD3hz_dOmAjH3eMwWpznQ6kG8pN1Nz-ZyP4e2SjHeSKXpIxara_rUT49XIRmfXyxlebtsX23D7viluzDcfvKgLSDXza78Acxme8ytGGkLeVd8obE94q2Zeosvjbh6LU', 'isOnline': false},
    {'name': 'Morgan', 'url': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDnGkSu8HdXh2vc6xOXMAmr0jXupHD6T0YCzg1Cs7X6J71rk9Luj7BY2XmAdYDd9JjowsiCK7wpPpGW-60D1X_Z_8Isp5gYzYXyUePI_vdEOZ8V1l5eX7jkkOt0XnHsf6GhkpsDt35jy7BbUMz2SIcnGaVwirxbFXzLmlghp9FcQrw2blplgh_CpK6nsnxxv-dnczS4y5MlTiXhXupSpWoA_ykv9-CRTD46P9xpK4CWKNnchUHRJyGgXyMuKjwRdGxljxAa1iZ-kvk', 'isOnline': true},
  ];

  void _sendMessage() async {
    if (_messageController.text.isNotEmpty && _user != null) {
      await _db.sendMessage(
        _groupId,
        _messageController.text,
        _user.email ?? 'Anonymous',
        _user.uid,
      );
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.slate900 : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? AppTheme.slate400 : AppTheme.slate600),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CS101 Study Group', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                ),
                const SizedBox(width: 4),
                Text('12 members online', style: textTheme.labelSmall?.copyWith(color: Colors.green, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(icon: Icon(Icons.search, color: isDark ? AppTheme.slate400 : AppTheme.slate600), onPressed: () {}),
          IconButton(icon: Icon(Icons.more_vert, color: isDark ? AppTheme.slate400 : AppTheme.slate600), onPressed: () {}),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: isDark ? AppTheme.slate800 : AppTheme.slate200, height: 1),
        ),
      ),
      body: Column(
        children: [
          // Online Members Horizontal List
          Container(
            height: 100,
            color: isDark ? AppTheme.slate900 : Colors.white,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _onlineMembers.length + 1,
              itemBuilder: (context, index) {
                if (index == _onlineMembers.length) {
                  return _buildOthersAvatar();
                }
                final member = _onlineMembers[index];
                return _buildMemberAvatar(member['name'], member['url'], member['isOnline'], member['isMe'] ?? false);
              },
            ),
          ),
          Container(color: isDark ? AppTheme.slate800 : AppTheme.slate200, height: 1),

          // Chat Area
          Expanded(
            child: Container(
              color: isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
              child: StreamBuilder<QuerySnapshot>(
                stream: _db.getMessages(_groupId),
                builder: (context, snapshot) {
                  final messages = snapshot.data?.docs ?? [];
                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length + 2, // + Typing Indicator + Date Separator
                    itemBuilder: (context, index) {
                      if (index == 0) return _buildTypingIndicator();
                      if (index == messages.length + 1) return _buildDateSeparator('Today');
                      
                      final data = messages[index - 1].data() as Map<String, dynamic>;
                      final isMe = data['senderUid'] == _user?.uid;
                      final timestamp = data['timestamp'] as Timestamp?;
                      final timeStr = timestamp != null 
                          ? "${timestamp.toDate().hour}:${timestamp.toDate().minute.toString().padLeft(2, '0')} AM"
                          : "Sending...";

                      return _buildMessageBubble(
                        name: data['senderName'] ?? 'Unknown',
                        message: data['message'] ?? '',
                        time: timeStr,
                        isMe: isMe,
                        avatarUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuBfzNRmDCJILwLA-ttS3KkgyQeRhDTWe3si38OHFPMwjmcl8jUaWrqMFW9XpBGgXNKyKkaGOGOZhDV7sgzUT1qxUEgkZo2gkhHVx9qJlFOan0pzuOMSTQ1cg90k-WK-nmVjerRHO4r7pdO68noPPYpmOHPQQjT85Lajx4CyD8XYlta9z3vQlVBchUzgj-7Sgh6rJi0S4o5iL5FNHxXwWr2YxXE42OJ0GgENLjiRFGPeL1mmILkIfNNMXINquTOA1dHGX5eT4bsf_C4',
                      );
                    },
                  );
                },
              ),
            ),
          ),

          // Message Input Area
          _buildInputArea(isDark, theme),
        ],
      ),
    );
  }

  Widget _buildMemberAvatar(String name, String url, bool isOnline, bool isMe) {
    return Padding(
      padding: const EdgeInsets.only(right: 24),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 56,
                height: 56,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: isMe ? AppTheme.primary : Colors.transparent, width: 2),
                ),
                child: CircleAvatar(backgroundImage: NetworkImage(url)),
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
          const SizedBox(height: 8),
          Text(name, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildOthersAvatar() {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppTheme.slate100.withValues(alpha: 0.8),
            shape: BoxShape.circle,
          ),
          child: const Center(child: Text('+8', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 14))),
        ),
        const SizedBox(height: 8),
        const Text('Others', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildDateSeparator(String label) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.slate200.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(label.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppTheme.slate500, letterSpacing: 1.5)),
        ),
      ),
    );
  }

  Widget _buildMessageBubble({required String name, required String message, required String time, required bool isMe, required String avatarUrl}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) CircleAvatar(backgroundImage: NetworkImage(avatarUrl), radius: 18),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Text(isMe ? 'Me' : name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.slate500)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isMe ? AppTheme.primary : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
                      bottomRight: isMe ? Radius.zero : const Radius.circular(16),
                    ),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2)),
                    ],
                    border: isMe ? null : Border.all(color: AppTheme.slate100),
                  ),
                  child: Text(
                    message,
                    style: TextStyle(color: isMe ? Colors.white : AppTheme.slate900, fontSize: 14, height: 1.4),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(time, style: const TextStyle(fontSize: 10, color: AppTheme.slate400)),
                    if (isMe) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.done_all, size: 14, color: AppTheme.primary),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (isMe) const SizedBox(width: 12),
          if (isMe) CircleAvatar(backgroundImage: NetworkImage(avatarUrl), radius: 18),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          CircleAvatar(backgroundImage: NetworkImage(_onlineMembers[4]['url']), radius: 14),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.slate100.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Text('Morgan is typing', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.slate500)),
                const SizedBox(width: 8),
                _buildDot(),
                _buildDot(),
                _buildDot(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot() {
    return Container(
      width: 4,
      height: 4,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: const BoxDecoration(color: AppTheme.slate400, shape: BoxShape.circle),
    );
  }

  Widget _buildInputArea(bool isDark, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.slate900 : Colors.white,
        border: Border(top: BorderSide(color: isDark ? AppTheme.slate800 : AppTheme.slate200)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.slate800.withValues(alpha: 0.5) : AppTheme.slate50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? AppTheme.slate700 : AppTheme.slate200),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildInputIcon(Icons.add_circle),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    maxLines: null,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ),
                _buildInputIcon(Icons.sentiment_satisfied),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: AppTheme.primary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: const Icon(Icons.send, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildQuickAction(Icons.image, 'GALLERY'),
              _buildQuickAction(Icons.attach_file, 'FILE'),
              _buildQuickAction(Icons.mic, 'VOICE'),
              _buildQuickAction(Icons.location_on, 'LOCATION'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputIcon(IconData icon) {
    return Container(
      height: 40,
      width: 40,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: AppTheme.slate500, size: 22),
    );
  }

  Widget _buildQuickAction(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.slate500),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppTheme.slate500, letterSpacing: 0.5)),
      ],
    );
  }
}

