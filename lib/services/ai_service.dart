import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AIService {
  static const String _apiKey = 'AIzaSyCiMbOAsO8BC5Z1EjPL_iBxNOufedyV97w';
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  User? get _currentUser => FirebaseAuth.instance.currentUser;

  // System context about CampusConnect
  static const String _systemContext = '''
You are CampusConnect AI Assistant - a helpful, friendly AI built into the CampusConnect app.
CampusConnect is a platform for university students to:
- Form study groups and collaborate on courses
- Find study partners with matching interests
- Schedule study sessions (both in-person and virtual)
- Chat with group members in real-time
- Track academic progress and get AI-powered recommendations

Key features you can help with:
1. Study Groups: Users can create/join groups for specific courses (e.g., CS101, ECON202)
2. Study Sessions: Users can schedule sessions with dates, times, and locations
3. Partner Matching: AI matches students based on courses, interests, and study habits
4. Chat: Real-time messaging within study groups
5. Profile: Students can set their name, school, department, and academic interests

When answering questions:
- Be helpful and encouraging about academics
- Provide study tips when relevant
- Help users navigate the app features
- Suggest study strategies and resources
- Be concise but thorough

You have access to user profiles, study groups, and can help match study partners.
''';

  // Send a message to AI and get response
  Future<String> chat(String userMessage, {List<Map<String, String>>? conversationHistory}) async {
    try {
      // Build conversation context
      List<Map<String, dynamic>> contents = [];
      
      // System context should be handled as a system instruction if possible, 
      // but for simple chat we'll include it in the prompt or as a first message.
      // Gemini 1.5 prefers "system_instruction" but we'll stick to contents for now for simplicity
      // or use a clear user/model prefix if needed.
      
      // Add conversation history if provided
      if (conversationHistory != null) {
        for (var msg in conversationHistory) {
          // Ensure role is either 'user' or 'model'
          String role = (msg['role'] == 'user') ? 'user' : 'model';
          contents.add({
            'role': role,
            'parts': [{'text': msg['content']}]
          });
        }
      } else {
         // If no history, add a small intro to guide the model
         contents.add({
          'role': 'user',
          'parts': [{'text': 'System: $_systemContext\n\nUser: $userMessage'}]
        });
      }

      // If we added history, we need to add the current user message if it's not already there
      if (conversationHistory != null && contents.isNotEmpty && contents.last['role'] != 'user') {
          contents.add({
            'role': 'user',
            'parts': [{'text': userMessage}]
          });
      }

      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': contents,
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 1024,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          return data['candidates'][0]['content']['parts'][0]['text'];
        }
        return 'I apologize, but I couldn\'t generate a response. Please try again.';
      } else {
        print('AI API Error: ${response.statusCode} - ${response.body}');
        return 'I\'m having trouble connecting right now. Please try again later.';
      }
    } catch (e) {
      print('AI Service Error: $e');
      return 'Sorry, I encountered an error. Please check your internet connection and try again.';
    }
  }

  // Get all users for partner matching
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      return snapshot.docs.map((doc) => {...doc.data(), 'uid': doc.id}).toList();
    } catch (e) {
      print('Error fetching users: $e');
      return [];
    }
  }

  // Get current user's profile
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final currentUser = _currentUser;
    if (currentUser == null) return null;
    try {
      final doc = await _firestore.collection('users').doc(currentUser.uid).get();
      if (doc.exists) {
        return {...doc.data() as Map<String, dynamic>, 'uid': doc.id};
      }
      return null;
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  // Find matching study partners based on interests
  Future<List<Map<String, dynamic>>> findStudyPartners() async {
    final currentUser = _currentUser;
    if (currentUser == null) return [];
    
    try {
      // Get current user's profile
      final currentUserProfile = await getCurrentUserProfile();
      if (currentUserProfile == null) return [];
      
      // Get all other users
      final allUsers = await getAllUsers();
      final otherUsers = allUsers.where((user) => user['uid'] != currentUser.uid).toList();
      
      if (otherUsers.isEmpty) return [];
      
      // Build prompt for AI to match partners
      final userInfo = '''
Current user profile:
- Name: ${currentUserProfile['name'] ?? 'Unknown'}
- School: ${currentUserProfile['school'] ?? 'Unknown'}
- Department: ${currentUserProfile['department'] ?? 'Unknown'}
- Interests: ${currentUserProfile['interests'] ?? 'Not specified'}

Available students to match:
${otherUsers.map((u) => '''
- ${u['name'] ?? 'Unknown'} (${u['department'] ?? 'Unknown'} at ${u['school'] ?? 'Unknown'})
  Interests: ${u['interests'] ?? 'Not specified'}
''').join('\n')}

Based on department, school, and interests, recommend the top 3 most compatible study partners for the current user.
Return ONLY a JSON array with the names of recommended partners in order of compatibility, like: ["Name1", "Name2", "Name3"]
''';

      final aiResponse = await chat(userInfo);
      
      // Parse AI response to get recommended names
      try {
        // Try to extract JSON array from response
        final jsonMatch = RegExp(r'\[.*?\]').firstMatch(aiResponse);
        if (jsonMatch != null) {
          final recommendedNames = List<String>.from(jsonDecode(jsonMatch.group(0)!));
          
          // Filter and return matching users
          final matchedPartners = otherUsers.where((user) {
            final userName = user['name']?.toString().toLowerCase() ?? '';
            return recommendedNames.any((name) => 
              userName.contains(name.toLowerCase()) || 
              name.toLowerCase().contains(userName)
            );
          }).toList();
          
          // If AI matching fails, return users from same department
          if (matchedPartners.isEmpty) {
            return otherUsers.where((user) => 
              user['department'] == currentUserProfile['department'] ||
              user['school'] == currentUserProfile['school']
            ).take(3).toList();
          }
          
          return matchedPartners.take(3).toList();
        }
      } catch (e) {
        print('Error parsing AI partner response: $e');
      }
      
      // Fallback: return users from same department/school
      return otherUsers.where((user) => 
        user['department'] == currentUserProfile['department'] ||
        user['school'] == currentUserProfile['school']
      ).take(3).toList();
      
    } catch (e) {
      print('Error finding study partners: $e');
      return [];
    }
  }

  // Save partner suggestion to Firestore
  Future<void> savePartnerSuggestion(String partnerUid, String partnerName) async {
    final currentUser = _currentUser;
    if (currentUser == null) return;
    
    await _firestore.collection('partner_suggestions').add({
      'userId': currentUser.uid,
      'partnerUid': partnerUid,
      'partnerName': partnerName,
      'status': 'pending', // pending, accepted, declined
      'suggestedAt': FieldValue.serverTimestamp(),
      'weekOf': _getWeekIdentifier(),
    });
  }

  // Get current week identifier (for weekly suggestions)
  String _getWeekIdentifier() {
    final now = DateTime.now();
    final weekNumber = ((now.difference(DateTime(now.year, 1, 1)).inDays) / 7).ceil();
    return '${now.year}-W$weekNumber';
  }

  // Check if user already has a suggestion this week
  Future<bool> hasWeeklySuggestion() async {
    final currentUser = _currentUser;
    if (currentUser == null) return false;
    
    final weekId = _getWeekIdentifier();
    final snapshot = await _firestore
        .collection('partner_suggestions')
        .where('userId', isEqualTo: currentUser.uid)
        .where('weekOf', isEqualTo: weekId)
        .get();
    
    return snapshot.docs.isNotEmpty;
  }

  // Get pending partner suggestions
  Future<List<Map<String, dynamic>>> getPendingSuggestions() async {
    final currentUser = _currentUser;
    if (currentUser == null) return [];
    
    final snapshot = await _firestore
        .collection('partner_suggestions')
        .where('userId', isEqualTo: currentUser.uid)
        .where('status', isEqualTo: 'pending')
        .orderBy('suggestedAt', descending: true)
        .get();
    
    return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
  }

  // Accept partner suggestion
  Future<void> acceptPartnerSuggestion(String suggestionId) async {
    await _firestore.collection('partner_suggestions').doc(suggestionId).update({
      'status': 'accepted',
      'respondedAt': FieldValue.serverTimestamp(),
    });
  }

  // Decline partner suggestion
  Future<void> declinePartnerSuggestion(String suggestionId) async {
    await _firestore.collection('partner_suggestions').doc(suggestionId).update({
      'status': 'declined',
      'respondedAt': FieldValue.serverTimestamp(),
    });
  }

  // Get weekly partner suggestion (generates new one if needed)
  Future<Map<String, dynamic>?> getWeeklyPartnerSuggestion() async {
    if (_currentUser == null) return null;
    
    // Check if already has suggestion this week
    final hasSuggestion = await hasWeeklySuggestion();
    if (hasSuggestion) {
      // Return existing suggestion
      final suggestions = await getPendingSuggestions();
      return suggestions.isNotEmpty ? suggestions.first : null;
    }
    
    // Generate new suggestion
    final partners = await findStudyPartners();
    if (partners.isEmpty) return null;
    
    final selectedPartner = partners.first;
    await savePartnerSuggestion(
      selectedPartner['uid'] ?? '',
      selectedPartner['name'] ?? 'Unknown',
    );
    
    return selectedPartner;
  }

  // Save last suggestion check time using Firestore
  Future<void> saveLastSuggestionCheck() async {
    final currentUser = _currentUser;
    if (currentUser == null) return;
    await _firestore.collection('user_settings').doc(currentUser.uid).set({
      'last_suggestion_check': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Check if should show suggestion (once per app open per week)
  Future<bool> shouldShowWeeklySuggestion() async {
    final currentUser = _currentUser;
    if (currentUser == null) return false;
    
    try {
      final doc = await _firestore.collection('user_settings').doc(currentUser.uid).get();
      if (!doc.exists) return true;
      
      final data = doc.data();
      if (data == null || data['last_suggestion_check'] == null) return true;
      
      final lastCheck = (data['last_suggestion_check'] as Timestamp).toDate();
      final now = DateTime.now();
      
      // Show suggestion if it's been more than 7 days
      return now.difference(lastCheck).inDays >= 7;
    } catch (e) {
      print('Error checking suggestion time: $e');
      return true;
    }
  }
}
