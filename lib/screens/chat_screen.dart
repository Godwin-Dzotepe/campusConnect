import 'dart:async';
import 'package:flutter/material.dart';
import 'package:campusconnect/services/mysql_service.dart';
import 'package:campusconnect/services/socket_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatScreen extends StatefulWidget {
  final String groupId;
  final String groupName;
  const ChatScreen({super.key, this.groupId = '', this.groupName = 'Study Group'});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final SocketService _socket = SocketService();
  final _user = FirebaseAuth.instance.currentUser;
  late final MySqlService _mysql;
  final List<dynamic> _messages = [];

  @override
  void initState() {
    super.initState();
    _mysql = MySqlService(uid: _user?.uid);
    _loadHistory();
    _socket.joinGroup(widget.groupId);
    _socket.onMessageReceived((data) {
      if (mounted) setState(() => _messages.insert(0, data));
    });
  }

  Future<void> _loadHistory() async {
    final history = await _mysql.getMessageHistory(widget.groupId);
    if (mounted) setState(() => _messages.addAll(history));
  }

  void _send() {
    if (_controller.text.isEmpty) return;
    _socket.sendMessage({
      'groupId': widget.groupId,
      'message': _controller.text,
      'senderName': _user?.email ?? 'Anonymous',
      'senderUid': _user?.uid,
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.groupName)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: _messages.length,
              itemBuilder: (context, i) {
                final m = _messages[i];
                final isMe = m['senderUid'] == _user?.uid;
                return ListTile(
                  title: Text(m['senderName'], style: TextStyle(fontSize: 10, color: Colors.grey)),
                  subtitle: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: isMe ? Colors.blue[100] : Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                    child: Text(m['message']),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(child: TextField(controller: _controller)),
                IconButton(icon: const Icon(Icons.send), onPressed: _send),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
