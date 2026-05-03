import 'dart:convert';
import 'dart:io' show Platform;
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class MySqlService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000';
    } else if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000';
    } else {
      return 'http://localhost:3000';
    }
  }

  final String? uid;
  MySqlService({this.uid});

  // --- Users ---
  Future<Map<String, dynamic>?> getUserData() async {
    if (uid == null) return null;
    try {
      final response = await http.get(Uri.parse('$baseUrl/users/$uid'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint('MySqlService: Error getting user data: $e');
      return null;
    }
  }

  Future<void> updateUserData(Map<String, dynamic> data) async {
    if (uid == null) return;
    try {
      await http.post(
        Uri.parse('$baseUrl/users'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({...data, 'uid': uid}),
      );
    } catch (e) {
      debugPrint('MySqlService: Error updating user data: $e');
    }
  }

  // --- Sessions ---
  Future<List<dynamic>> getSessions() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/sessions'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      debugPrint('MySqlService: Error getting sessions: $e');
      return [];
    }
  }

  Future<void> addSession(Map<String, dynamic> data) async {
    try {
      await http.post(
        Uri.parse('$baseUrl/sessions'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({...data, 'createdByUid': uid}),
      );
    } catch (e) {
      debugPrint('MySqlService: Error adding session: $e');
    }
  }

  // --- Groups ---
  Future<List<dynamic>> getGroups() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/groups'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      debugPrint('MySqlService: Error getting groups: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getGroupDetail(String groupId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/groups/$groupId'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint('MySqlService: Error getting group detail: $e');
      return null;
    }
  }

  Future<String?> createGroup(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/groups'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({...data, 'createdByUid': uid}),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final result = json.decode(response.body);
        return result['id'];
      }
      return null;
    } catch (e) {
      debugPrint('MySqlService: Error creating group: $e');
      return null;
    }
  }

  // --- Messages ---
  Future<List<dynamic>> getMessageHistory(String groupId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/messages/$groupId'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      debugPrint('MySqlService: Error getting message history: $e');
      return [];
    }
  }

  // --- Notifications ---
  Future<List<dynamic>> getNotifications() async {
    if (uid == null) return [];
    try {
      final response = await http.get(Uri.parse('$baseUrl/notifications/$uid'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      debugPrint('MySqlService: Error getting notifications: $e');
      return [];
    }
  }
}
