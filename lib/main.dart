import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:campusconnect/firebase_options.dart';
import 'package:campusconnect/theme.dart';
import 'package:campusconnect/screens/welcome_screen.dart';
import 'package:campusconnect/screens/login_screen.dart';
import 'package:campusconnect/screens/dashboard_screen.dart';
import 'package:campusconnect/screens/profile_screen.dart';
import 'package:campusconnect/screens/create_group_screen.dart';
import 'package:campusconnect/screens/chat_screen.dart';
import 'package:campusconnect/screens/session_detail_screen.dart';
import 'package:campusconnect/screens/ai_chat_screen.dart';
import 'package:campusconnect/screens/department_hub_screen.dart';
import 'package:campusconnect/screens/privacy_screen.dart';
import 'package:campusconnect/screens/splash_screen.dart';
import 'package:campusconnect/screens/notifications_screen.dart';
import 'package:campusconnect/screens/student_search_screen.dart';
import 'package:campusconnect/screens/flashcard_screen.dart';
import 'package:campusconnect/screens/feed_screen.dart';
import 'package:campusconnect/services/notification_service.dart';
import 'package:campusconnect/services/socket_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (kIsWeb) {
    try {
      await FirebaseFirestore.instance.clearPersistence();
    } catch (_) {
      // Ignore if persistence cannot be cleared in active tabs.
    }
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );
  }

  await NotificationService.instance.initialize();
  
  // Initialize Real-time Socket Connection
  SocketService().connect();
  
  runApp(const CampusConnectApp());
}

class CampusConnectApp extends StatefulWidget {
  const CampusConnectApp({super.key});

  @override
  State<CampusConnectApp> createState() => _CampusConnectAppState();
}

class _CampusConnectAppState extends State<CampusConnectApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  late final String _initialRoute;

  @override
  void initState() {
    super.initState();
    final defaultRoute = ui.PlatformDispatcher.instance.defaultRouteName;
    _initialRoute = defaultRoute.isEmpty ? '/' : defaultRoute;
  }

  void _handleThemeModeChanged(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusConnect',
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: _themeMode,
      debugShowCheckedModeBanner: false,
      initialRoute: _initialRoute,
      routes: {
        '/': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/profile': (context) => ProfileScreen(
              currentThemeMode: _themeMode,
              onThemeModeChanged: _handleThemeModeChanged,
            ),
        '/create-group': (context) => const CreateGroupScreen(),
        '/groups': (context) => const DepartmentHubScreen(),
        '/chat': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is Map) {
            return ChatScreen(
              groupId: (args['groupId'] as String?) ?? '',
              groupName: (args['groupName'] as String?) ?? 'Study Group',
            );
          }
          return const ChatScreen();
        },
        '/schedule': (context) => const SessionDetailScreen(),
        '/ai-chat': (context) => const AIChatScreen(),
        '/privacy': (context) => const PrivacyScreen(),
        '/terms': (context) => const TermsScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/search': (context) => const StudentSearchScreen(),
        '/flashcards': (context) => const FlashcardScreen(),
        '/feed': (context) => const FeedScreen(),
      },
    );
  }
}
