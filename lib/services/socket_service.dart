import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  late IO.Socket socket;
  
  static String get _serverUrl {
    if (kIsWeb) {
      return 'http://localhost:3000';
    } else if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000';
    } else {
      return 'http://localhost:3000';
    }
  }

  void connect() {
    debugPrint('SocketService: Connecting to $_serverUrl...');
    socket = IO.io(_serverUrl, IO.OptionBuilder()
      .setTransports(['websocket'])
      .disableAutoConnect()
      .setReconnectionAttempts(3)
      .build());

    socket.connect();

    socket.onConnect((_) {
      debugPrint('SocketService: Connected to server');
    });

    socket.onDisconnect((_) {
      debugPrint('SocketService: Disconnected from server');
    });

    socket.onConnectError((data) {
      debugPrint('SocketService: Connection error: $data');
    });
  }

  void registerUser(String uid) {
    socket.emit('register_user', uid);
  }

  void joinGroup(String groupId) {
    socket.emit('join_group', groupId);
  }

  void setTyping(String groupId, String senderName, bool isTyping) {
    socket.emit('typing', {
      'groupId': groupId,
      'senderName': senderName,
      'isTyping': isTyping,
    });
  }

  void onUserTyping(Function(Map<String, dynamic>) callback) {
    socket.on('user_typing', (data) {
      callback(Map<String, dynamic>.from(data));
    });
  }

  void sendMessage(Map<String, dynamic> data) {
    socket.emit('send_message', data);
  }

  void onMessageReceived(Function(Map<String, dynamic>) callback) {
    socket.on('receive_message', (data) {
      callback(Map<String, dynamic>.from(data));
    });
  }

  void onNotificationReceived(Function(Map<String, dynamic>) callback) {
    socket.on('notification', (data) {
      callback(Map<String, dynamic>.from(data));
    });
  }

  void disconnect() {
    socket.disconnect();
  }
}
