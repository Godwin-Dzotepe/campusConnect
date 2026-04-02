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
import 'package:campusconnect/screens/group_detail_screen.dart';
import 'package:campusconnect/screens/ai_chat_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const CampusConnectApp());
}

class CampusConnectApp extends StatelessWidget {
  const CampusConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusConnect',
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/create-group': (context) => const CreateGroupScreen(),
        '/groups': (context) => const GroupDetailScreen(),
        '/chat': (context) => const ChatScreen(),
        '/schedule': (context) => const SessionDetailScreen(),
        '/ai-chat': (context) => const AIChatScreen(),
      },
    );
  }
}
