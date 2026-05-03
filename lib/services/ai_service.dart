import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AIService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: 'AIzaSyCQv3drD8PciUVDNKRCrOrGqT6z3LC2bWY');
  static const String _model = 'gemini-2.0-flash';
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent';
  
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
      if (_apiKey.isEmpty) {
        return 'AI is not configured yet. Set GEMINI_API_KEY using --dart-define and restart the app.';
      }

      // Build conversation contents
      List<Map<String, dynamic>> contents = [];

      // Add conversation history if provided (exclude the current message — we add it below)
      if (conversationHistory != null) {
        for (var msg in conversationHistory) {
          String role = (msg['role'] == 'user') ? 'user' : 'model';
          contents.add({
            'role': role,
            'parts': [{'text': msg['content']}]
          });
        }
      }

      // Always append the current user message as the last entry
      contents.add({
        'role': 'user',
        'parts': [{'text': userMessage}]
      });

      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'systemInstruction': {
            'parts': [{'text': _systemContext}]
          },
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
        debugPrint('AI API Error: ${response.statusCode} - ${response.body}');
        return 'I\'m having trouble connecting right now. Please try again later.';
      }
    } catch (e) {
      debugPrint('AI Service Error: $e');
      return 'Sorry, I encountered an error. Please check your internet connection and try again.';
    }
  }

  // Get all users for partner matching (capped to avoid large reads)
  Future<List<Map<String, dynamic>>> getAllUsers({int limit = 100}) async {
    try {
      final snapshot = await _firestore.collection('users').limit(limit).get();
      return snapshot.docs.map((doc) => {...doc.data(), 'uid': doc.id}).toList();
    } catch (e) {
      debugPrint('Error fetching users: $e');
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
      debugPrint('Error fetching user profile: $e');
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
        debugPrint('Error parsing AI partner response: $e');
      }
      
      // Fallback: return users from same department/school
      return otherUsers.where((user) => 
        user['department'] == currentUserProfile['department'] ||
        user['school'] == currentUserProfile['school']
      ).take(3).toList();
      
    } catch (e) {
      debugPrint('Error finding study partners: $e');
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

  // Generate flashcards from text or a topic
  Future<List<Map<String, String>>> generateFlashcards(String content) async {
    final topic = content.trim().isEmpty ? 'General Study Skills' : content.trim();

    if (_apiKey.isEmpty) {
      return _fallbackFlashcards(topic);
    }

    try {
      final prompt = '''
Generate 5-8 high-quality study flashcards based on the following content or topic: "$topic".
Return ONLY a JSON array of objects with "question" and "answer" keys.
Example format: [{"question": "What is...", "answer": "It is..."}]
''';
      final aiResponse = await chat(prompt);

      // Strip markdown code fences the model sometimes wraps around JSON
      final stripped = aiResponse
          .replaceAll(RegExp(r'```json\s*', caseSensitive: false), '')
          .replaceAll(RegExp(r'```\s*'), '')
          .trim();

      final jsonMatch = RegExp(r'\[.*?\]', dotAll: true).firstMatch(stripped);
      if (jsonMatch != null) {
        final List<dynamic> decoded = jsonDecode(jsonMatch.group(0)!);
        final cards = decoded.map((item) => {
          'question': item['question']?.toString() ?? '',
          'answer': item['answer']?.toString() ?? '',
        }).where((item) => item['question']!.trim().isNotEmpty && item['answer']!.trim().isNotEmpty).toList();

        if (cards.isNotEmpty) {
          return cards;
        }
      }
      return _fallbackFlashcards(topic);
    } catch (e) {
      debugPrint('Error generating flashcards: $e');
      return _fallbackFlashcards(topic);
    }
  }

  List<Map<String, String>> _fallbackFlashcards(String topic) {
    return <Map<String, String>>[
      {
        'question': 'What is the core idea behind $topic?',
        'answer': 'Break $topic into smaller concepts, understand each one, then connect them together with examples.',
      },
      {
        'question': 'How can I study $topic more effectively in one session?',
        'answer': 'Use 25-5 focus blocks: 25 minutes active recall and 5 minutes review, repeated 3-4 times.',
      },
      {
        'question': 'What is active recall and why is it useful for $topic?',
        'answer': 'Active recall means testing yourself from memory. It strengthens long-term retention better than re-reading notes.',
      },
      {
        'question': 'How does spaced repetition help with $topic?',
        'answer': 'Reviewing material at increasing intervals helps transfer facts and concepts into long-term memory.',
      },
      {
        'question': 'What is one quick way to check if I really understand $topic?',
        'answer': 'Teach the concept in simple words to someone else or write a one-minute explanation without looking at notes.',
      },
    ];
  }

  // Get a fun icebreaker for study partners
  Future<String> getStudyIcebreaker(String partnerName, String department) async {
    try {
      final prompt = 'Generate a short, friendly, and fun icebreaker message (1-2 sentences) for a student to send to their new study partner $partnerName who is also in the $department department. Make it specific to students and include a small academic-related joke or encouragement.';
      return await chat(prompt);
    } catch (e) {
      debugPrint('Error getting icebreaker: $e');
      return 'Hey $partnerName! Excited to study $department together. What is your favorite study spot on campus?';
    }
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
    try {
      final snapshot = await _firestore
          .collection('partner_suggestions')
          .where('userId', isEqualTo: currentUser.uid)
          .where('weekOf', isEqualTo: weekId)
          .get();
      return snapshot.docs.isNotEmpty;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return false;
      rethrow;
    }
  }

  // Get pending partner suggestions
  Future<List<Map<String, dynamic>>> getPendingSuggestions() async {
    final currentUser = _currentUser;
    if (currentUser == null) return [];

    try {
      final snapshot = await _firestore
          .collection('partner_suggestions')
          .where('userId', isEqualTo: currentUser.uid)
          .where('status', isEqualTo: 'pending')
          .orderBy('suggestedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return [];
      rethrow;
    }
  }

  // Accept partner suggestion
  Future<void> acceptPartnerSuggestion(String suggestionId) async {
    try {
      await _firestore.collection('partner_suggestions').doc(suggestionId).update({
        'status': 'accepted',
        'respondedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return;
      rethrow;
    }
  }

  // Decline partner suggestion
  Future<void> declinePartnerSuggestion(String suggestionId) async {
    try {
      await _firestore.collection('partner_suggestions').doc(suggestionId).update({
        'status': 'declined',
        'respondedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return;
      rethrow;
    }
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
    try {
      await _firestore.collection('user_settings').doc(currentUser.uid).set({
        'last_suggestion_check': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return;
      rethrow;
    }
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
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied' && kDebugMode) {
        debugPrint('Error checking suggestion time: $e');
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error checking suggestion time: $e');
      }
      return false;
    }
  }
}
