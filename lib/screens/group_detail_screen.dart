import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:campusconnect/theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:campusconnect/services/database_service.dart';
import 'package:campusconnect/services/mysql_service.dart';
import 'package:campusconnect/services/socket_service.dart';
import 'package:campusconnect/screens/video_call_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;
  final String groupName;

  const GroupDetailScreen({
    super.key,
    this.groupId = '',
    this.groupName = 'Study Group',
  });

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late final DatabaseService _dbService;
  late final MySqlService _mysqlService;
  final SocketService _socket = SocketService();
  final User? _user = FirebaseAuth.instance.currentUser;
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  static const String _defaultImageUrl =
      'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?auto=format&fit=crop&q=80&w=200';

  List<Map<String, dynamic>> _messages = [];
  bool _isLoadingMessages = true;
  String _currentUserName = 'Student';

  Map<String, dynamic> _asMap(dynamic raw) {
    return raw is Map<String, dynamic> ? raw : <String, dynamic>{};
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 0);
    _dbService = DatabaseService(uid: _user?.uid);
    _mysqlService = MySqlService(uid: _user?.uid);
    _setupChat();
  }

  Future<void> _setupChat() async {
    if (widget.groupId.isNotEmpty) {
      _socket.connect();
      _socket.joinGroup(widget.groupId);
      _socket.onMessageReceived((message) {
        if (mounted && message['groupId'] == widget.groupId) {
          setState(() {
            _messages.insert(0, message);
          });
        }
      });
      
      final history = await _mysqlService.getMessageHistory(widget.groupId);
      final userData = await _mysqlService.getUserData();
      
      if (mounted) {
        setState(() {
          _messages = List<Map<String, dynamic>>.from(history);
          _currentUserName = (userData?['name'] ?? 'Student').toString();
          _isLoadingMessages = false;
        });
      }
    } else {
      if (mounted) setState(() => _isLoadingMessages = false);
    }
  }

  @override
  void dispose() {
    _socket.disconnect();
    _tabController.dispose();
    _chatController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'resource',
            onPressed: _showAddResourceDialog,
            label: Text('Add Resource', style: TextStyle(color: isDark ? Colors.white : AppTheme.slate700, fontWeight: FontWeight.bold, fontSize: 13)),
            icon: Icon(Icons.add, color: isDark ? Colors.white : AppTheme.slate700),
            backgroundColor: isDark ? AppTheme.slate900 : Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30), side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.1))),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'call',
            onPressed: () {
              if (widget.groupId.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No group selected.')),
                );
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VideoCallScreen(
                    groupId: widget.groupId,
                    groupName: widget.groupName,
                  ),
                ),
              );
            },
            label: const Text('Start a Call', style: TextStyle(fontWeight: FontWeight.bold)),
            icon: const Icon(Icons.video_call),
            backgroundColor: colorScheme.primary,
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          const SizedBox(height: 80), // Space for bottom nav
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildCustomAppBar(theme, textTheme, colorScheme),
            _buildGroupHeader(isDark, colorScheme, textTheme),
            Container(
              color: theme.scaffoldBackgroundColor,
              child: TabBar(
                controller: _tabController,
                indicatorColor: colorScheme.primary,
                indicatorWeight: 3,
                labelColor: colorScheme.primary,
                unselectedLabelColor: AppTheme.slate500,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                tabs: const [
                  Tab(text: 'Chat'),
                  Tab(text: 'Resources'),
                  Tab(text: 'Sessions'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildChatTab(isDark, colorScheme),
                  _buildResourcesTab(isDark, colorScheme, textTheme),
                  _buildSessionsTab(isDark, colorScheme, textTheme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomAppBar(ThemeData theme, TextTheme textTheme, ColorScheme colorScheme) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor.withValues(alpha: 0.8),
        border: Border(bottom: BorderSide(color: colorScheme.primary.withValues(alpha: 0.1))),
      ),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
          Expanded(child: Center(child: Text(widget.groupName, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)))),
          IconButton(icon: const Icon(Icons.search), onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Search coming soon.')));
          }),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
    );
  }

  Widget _buildGroupHeader(bool isDark, ColorScheme colorScheme, TextTheme textTheme) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _mysqlService.getGroupDetail(widget.groupId),
      builder: (context, snapshot) {
        String name = widget.groupName;
        String description = 'Study Group';
        String imageUrl = _defaultImageUrl;
        int memberCount = 0;

        if (snapshot.connectionState == ConnectionState.done && snapshot.data != null) {
          final data = snapshot.data!;
          name = (data['name'] ?? widget.groupName).toString();
          description = (data['description'] ?? 'Study Group').toString();
          imageUrl = (data['imageUrl'] ?? imageUrl).toString();
          memberCount = data['memberCount'] is num ? (data['memberCount'] as num).toInt() : 0;
        }

        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.slate900.withValues(alpha: 0.5) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colorScheme.primary.withValues(alpha: 0.05)),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 80,
                width: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: NetworkImage(imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -0.5)),
                    Text(description, style: TextStyle(color: AppTheme.slate500, fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildAvatarStack(),
                        const SizedBox(width: 8),
                        Text('$memberCount MEMBERS • ACTIVE NOW', style: TextStyle(color: colorScheme.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildAvatarStack() {
    return SizedBox(
      width: 50,
      height: 24,
      child: Stack(
        children: [
          _buildStackedAvatar('https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&q=80&w=100', 0),
          _buildStackedAvatar('https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=100', 14),
          _buildStackedAvatar('https://images.unsplash.com/photo-1438761681033-6461ffad8d80?auto=format&fit=crop&q=80&w=100', 28),
        ],
      ),
    );
  }

  Widget _buildStackedAvatar(String url, double left) {
    return Positioned(
      left: left,
      child: Container(
        padding: const EdgeInsets.all(1.5),
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: CircleAvatar(radius: 10, backgroundImage: NetworkImage(url)),
      ),
    );
  }

  Widget _buildResourcesTab(bool isDark, ColorScheme colorScheme, TextTheme textTheme) {
    return StreamBuilder<QuerySnapshot>(
      stream: _dbService.getResources(widget.groupId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final resources = snapshot.data?.docs ?? [];

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildSectionHeader('Group Library', '${resources.length} files', textTheme),
            const SizedBox(height: 16),
            if (resources.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(40.0),
                  child: Column(
                    children: [
                      Icon(Icons.folder_open_rounded, size: 64, color: AppTheme.slate300),
                      const SizedBox(height: 16),
                      Text('No resources yet.', style: TextStyle(color: AppTheme.slate500)),
                      const Text('Be the first to share something!', style: TextStyle(color: AppTheme.slate400, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ...resources.map((doc) {
              final data = _asMap(doc.data());
              final fileType = (data['fileType'] ?? '').toString();
              return _buildResourceCard(
                (data['title'] ?? 'Untitled').toString(),
                '${fileType.isEmpty ? 'FILE' : fileType.toUpperCase()} • Shared by ${(data['uploadedBy'] ?? 'Student').toString()}',
                _getIconForType(fileType),
                _getColorForType(fileType),
                isDark,
                colorScheme,
                isLink: fileType == 'link',
              );
            }),
            
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Active Members', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                _buildOnlineIndicator(),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 90,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildMemberItem('Alex J.', 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?auto=format&fit=crop&q=80&w=100', true, colorScheme),
                  _buildMemberItem('Sarah L.', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&q=80&w=100', true, colorScheme),
                  _buildMemberItem('Mike T.', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=100', true, colorScheme),
                  _buildMemberItem('Jordan B.', 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?auto=format&fit=crop&q=80&w=100', true, colorScheme),
                ],
              ),
            ),
          ],
        );
      }
    );
  }

  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'pdf': return Icons.picture_as_pdf;
      case 'doc':
      case 'docx': return Icons.description;
      case 'link': return Icons.link;
      case 'image': return Icons.image;
      default: return Icons.insert_drive_file;
    }
  }

  Color _getColorForType(String type) {
    switch (type.toLowerCase()) {
      case 'pdf': return Colors.red;
      case 'doc':
      case 'docx': return Colors.blue;
      case 'link': return Colors.orange;
      case 'image': return Colors.purple;
      default: return AppTheme.slate500;
    }
  }

  void _showAddResourceDialog() {
    final titleController = TextEditingController();
    final urlController = TextEditingController();
    String selectedType = 'pdf';

    showDialog(
      context: context,
      builder: (context) {
        final navigator = Navigator.of(context);
        return AlertDialog(
          title: const Text('Share Resource'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Resource Title (e.g. Week 4 Notes)'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                items: ['pdf', 'doc', 'link', 'image'].map((t) => DropdownMenuItem(value: t, child: Text(t.toUpperCase()))).toList(),
                onChanged: (v) => selectedType = v!,
                decoration: const InputDecoration(labelText: 'Resource Type'),
              ),

              const SizedBox(height: 12),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(labelText: 'URL or File Link'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => navigator.pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isNotEmpty && urlController.text.isNotEmpty) {
                  final userData = await _dbService.getUserData();
                  final userName = (userData.data() as Map<String, dynamic>?)?['name'] ?? 'Student';
                  
                  await _dbService.uploadResource(
                    groupId: widget.groupId,
                    title: titleController.text,
                    fileName: titleController.text,
                    fileType: selectedType,
                    fileUrl: urlController.text,
                    uploadedBy: userName,
                  );
                  navigator.pop();
                }
              },
              child: const Text('Share'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, String action, TextTheme textTheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
        Text(action, style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }

  Widget _buildResourceCard(String title, String info, IconData icon, Color iconColor, bool isDark, ColorScheme colorScheme, {bool isLink = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.slate900.withValues(alpha: 0.4) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(info, style: TextStyle(color: AppTheme.slate500, fontSize: 11)),
              ],
            ),
          ),
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(color: colorScheme.primary.withValues(alpha: 0.05), shape: BoxShape.circle),
            child: Icon(isLink ? Icons.open_in_new : Icons.download, color: colorScheme.primary, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildOnlineIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: const Row(
        children: [
          Icon(Icons.circle, size: 8, color: Colors.green),
          SizedBox(width: 6),
          Text('12 ONLINE', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w900, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildMemberItem(String name, String url, bool isOnline, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Column(
        children: [
          Opacity(
            opacity: isOnline ? 1.0 : 0.5,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: isOnline ? colorScheme.primary : AppTheme.slate300, width: 2),
              ),
              child: CircleAvatar(radius: 24, backgroundImage: NetworkImage(url)),
            ),
          ),
          const SizedBox(height: 6),
          Text(name, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isOnline ? AppTheme.slate900 : AppTheme.slate400)),
        ],
      ),
    );
  }

  Widget _buildChatTab(bool isDark, ColorScheme colorScheme) {
    if (widget.groupId.isEmpty) {
      return const Center(child: Text('No group selected.'));
    }
    return Column(
      children: [
        Expanded(
          child: _isLoadingMessages
            ? const Center(child: CircularProgressIndicator())
            : _messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded, size: 56, color: AppTheme.slate300),
                      const SizedBox(height: 12),
                      Text('No messages yet.', style: TextStyle(color: AppTheme.slate500)),
                      const SizedBox(height: 4),
                      Text('Be the first to say something!', style: TextStyle(color: AppTheme.slate400, fontSize: 12)),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _chatScrollController,
                  reverse: true,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final data = _messages[index];
                    final isMe = data['senderUid'] == _user?.uid;
                    final senderName = (data['senderName'] ?? 'Student').toString();
                    final message = (data['message'] ?? '').toString();
                    final tsStr = data['timestamp']?.toString() ?? '';
                    String timeStr = '';
                    if (tsStr.isNotEmpty) {
                      final dt = DateTime.tryParse(tsStr)?.toLocal();
                      if (dt != null) {
                        timeStr = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
                      }
                    }
                    return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isMe ? colorScheme.primary : (isDark ? AppTheme.slate800 : AppTheme.slate100),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(isMe ? 16 : 4),
                          bottomRight: Radius.circular(isMe ? 4 : 16),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                        children: [
                          if (!isMe)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(senderName, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colorScheme.primary)),
                            ),
                          Text(message, style: TextStyle(fontSize: 14, color: isMe ? Colors.white : (isDark ? Colors.white : AppTheme.slate900))),
                          if (timeStr.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(timeStr, style: TextStyle(fontSize: 10, color: isMe ? Colors.white60 : AppTheme.slate400)),
                            ),
                        ],
                      ),
                    ),
                  );
                },
                ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.slate950 : Colors.white,
            border: Border(top: BorderSide(color: colorScheme.primary.withValues(alpha: 0.08))),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Message ${widget.groupName}...',
                    hintStyle: TextStyle(color: AppTheme.slate400),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: isDark ? AppTheme.slate800 : AppTheme.slate100,
                  ),
                  onSubmitted: (_) => _sendChatMessage(),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _sendChatMessage,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: colorScheme.primary, shape: BoxShape.circle),
                  child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _sendChatMessage() {
    final text = _chatController.text.trim();
    final user = _user;
    if (text.isEmpty || user == null || widget.groupId.isEmpty) return;

    _chatController.clear();

    final payload = {
      'groupId': widget.groupId,
      'senderUid': user.uid,
      'senderName': _currentUserName,
      'message': text,
      'messageType': 'text',
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    setState(() {
      _messages.insert(0, payload);
    });

    _socket.sendMessage(payload);
  }

  Widget _buildSessionsTab(bool isDark, ColorScheme colorScheme, TextTheme textTheme) {
    return StreamBuilder<QuerySnapshot>(
      stream: _dbService.sessions,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error loading sessions.', style: TextStyle(color: AppTheme.slate500)));
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_outlined, size: 56, color: AppTheme.slate300),
                const SizedBox(height: 12),
                Text('No sessions yet.', style: TextStyle(color: AppTheme.slate500)),
                const SizedBox(height: 4),
                const Text('Schedule a session from the calendar.', style: TextStyle(color: AppTheme.slate400, fontSize: 12)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = _asMap(docs[index].data());
            return _buildSessionCard(data, isDark, colorScheme, textTheme);
          },
        );
      },
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> data, bool isDark, ColorScheme colorScheme, TextTheme textTheme) {
    final title = (data['title'] ?? 'Untitled Session').toString();
    final month = (data['month'] ?? '').toString();
    final day = (data['day'] ?? '').toString();
    final time = (data['time'] ?? '').toString();
    final location = (data['location'] ?? 'TBD').toString();
    final isVideoCall = data['isVideoCall'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.slate900.withValues(alpha: 0.5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(color: colorScheme.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                Text(month.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: colorScheme.primary)),
                Text(day, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: colorScheme.primary)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(isVideoCall ? Icons.videocam_outlined : Icons.location_on_outlined, size: 13, color: AppTheme.slate400),
                    const SizedBox(width: 4),
                    Expanded(child: Text(isVideoCall ? 'Video Call' : location, style: TextStyle(fontSize: 12, color: AppTheme.slate500), overflow: TextOverflow.ellipsis)),
                  ],
                ),
                if (time.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      children: [
                        Icon(Icons.access_time_outlined, size: 13, color: AppTheme.slate400),
                        const SizedBox(width: 4),
                        Text(time, style: TextStyle(fontSize: 12, color: AppTheme.slate500)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, {bool isActive = false, ColorScheme? colorScheme}) {
    final color = isActive ? colorScheme!.primary : AppTheme.slate400;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
      ],
    );
  }
}







