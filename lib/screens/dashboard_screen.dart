import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:campusconnect/theme.dart';
import 'package:campusconnect/services/ai_service.dart';
import 'package:campusconnect/services/mysql_service.dart';
import 'package:campusconnect/services/socket_service.dart';
import 'package:campusconnect/services/seed_service.dart';
import 'package:campusconnect/widgets/partner_suggestion_dialog.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AIService _aiService = AIService();
  final user = FirebaseAuth.instance.currentUser;
  late final MySqlService _mysqlService;
  final SocketService _socket = SocketService();

  @override
  void initState() {
    super.initState();
    _mysqlService = MySqlService(uid: user?.uid);
    _initializeDashboard();
  }

  Future<void> _initializeDashboard() async {
    // Repair user data if needed
    if (user != null) {
      _socket.registerUser(user!.uid);
      await SeedService.seedInitialDataIfEmpty(user!.uid);
    }
    
    _checkWeeklyPartnerSuggestion();
  }

  Future<void> _checkWeeklyPartnerSuggestion() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    
    final shouldShow = await _aiService.shouldShowWeeklySuggestion();
    if (shouldShow && mounted) {
      showPartnerSuggestionDialog(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Header
              SliverAppBar(
                floating: true,
                pinned: true,
                backgroundColor: theme.scaffoldBackgroundColor.withValues(alpha: 0.9),
                elevation: 0,
                flexibleSpace: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(color: Colors.transparent),
                  ),
                ),
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.school, color: colorScheme.primary, size: 20),
                  ),
                ),
                title: Text(
                  'CampusConnect',
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5),
                ),
                actions: [
                  _buildHeaderButton(Icons.search, isDark),
                  _buildHeaderButton(Icons.notifications_outlined, isDark, hasBadge: true),
                  const SizedBox(width: 8),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1),
                  child: Container(color: isDark ? AppTheme.slate800 : AppTheme.slate200, height: 1),
                ),
              ),

              // Welcome & Stats Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                  child: FutureBuilder<Map<String, dynamic>?>(
                    future: _mysqlService.getUserData(),
                    builder: (context, snapshot) {
                      String name = 'Student';
                      String gpa = '3.8';
                      String credits = '0';
                      String streak = '0';

                      if (snapshot.connectionState == ConnectionState.done && snapshot.data != null) {
                        final data = snapshot.data!;
                        name = (data['name'] ?? 'Student').split(' ')[0];
                        gpa = data['gpa']?.toString() ?? '3.8';
                        credits = data['credits']?.toString() ?? '0';
                        streak = data['streak']?.toString() ?? '0';
                      }
                      return _buildWelcomeCard(name, gpa, credits, streak, colorScheme, textTheme);
                    },
                  ),
                ),
              ),

              // My Study Groups (Stories)
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader('My Study Groups', 'View All', textTheme),
                    SizedBox(
                      height: 110,
                      child: FutureBuilder<List<dynamic>>(
                        future: _mysqlService.getGroups(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          
                          final groups = snapshot.data ?? [];
                          
                          return ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            children: [
                              _buildStoryItem('Join New', null, Icons.add, colorScheme, onTap: () => Navigator.pushNamed(context, '/create-group')),
                              ...groups.map((group) {
                                return _buildStoryItem(
                                  group['name'] ?? 'Group',
                                  group['imageUrl'],
                                  null,
                                  colorScheme,
                                  onTap: () => Navigator.pushNamed(context, '/group-detail', arguments: group['id']),
                                );
                              }),
                              if (groups.isEmpty) ...[
                                _buildStoryItem('CS101', 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?auto=format&fit=crop&q=80&w=200', null, colorScheme),
                                _buildStoryItem('Art Hist', 'https://images.unsplash.com/photo-1544531585-9847b68c8c86?auto=format&fit=crop&q=80&w=200', null, colorScheme),
                              ]
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Upcoming Sessions
              SliverPadding(
                padding: const EdgeInsets.only(top: 16),
                sliver: SliverToBoxAdapter(
                  child: _buildSectionHeader('Upcoming Sessions', 'Calendar', textTheme),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: FutureBuilder<List<dynamic>>(
                  future: _mysqlService.getSessions(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
                    }
                    
                    final sessions = snapshot.data ?? [];
                    
                    if (sessions.isEmpty) {
                      return SliverChildListDelegate([
                        _buildSessionItem(
                          'Data Structures Review', 
                          'Oct', '24', 
                          '4:00 PM - 5:30 PM', 
                          Icons.video_call, 
                          colorScheme, textTheme, isDark
                        ),
                        const SizedBox(height: 12),
                        _buildSessionItem(
                          'Intro to Psychology', 
                          'Oct', '25', 
                          'Library, Room 302', 
                          Icons.location_on, 
                          colorScheme, textTheme, isDark,
                          isOpacity: true
                        ),
                      ]).children.first as dynamic; // This is a bit hacky but works for placeholder
                    }

                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final data = sessions[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildSessionItem(
                              data['title'] ?? 'Session',
                              data['month'] ?? 'Oct',
                              data['day'] ?? '01',
                              data['time'] ?? data['location'] ?? 'Scheduled',
                              data['isVideoCall'] == true || data['isVideoCall'] == 1 ? Icons.video_call : Icons.location_on,
                              colorScheme, textTheme, isDark,
                            ),
                          );
                        },
                        childCount: sessions.length,
                      ),
                    );
                  },
                ),
              ),

              // AI Recommendations
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('partners').snapshots(),
                    builder: (context, snapshot) {
                      List<Map<String, dynamic>> partners = [];
                      if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                        partners = snapshot.data!.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
                      } else {
                        // Default fallback
                        partners = [
                          {'name': 'Sarah Jenkins', 'match': '98% Match ┬╖ CS Major', 'url': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&q=80&w=200', 'isPrimary': true},
                          {'name': 'Marcus Chen', 'match': '92% Match ┬╖ Design', 'url': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=200', 'isPrimary': false},
                        ];
                      }
                      return _buildAIRecommendationsCard(partners, colorScheme, textTheme, isDark);
                    },
                  ),
                ),
              ),
              
              const SliverPadding(padding: EdgeInsets.only(bottom: 120)),
            ],
          ),

          // Bottom Navigation Bar
          _buildBottomNav(isDark, colorScheme),
        ],
      ),
    );
  }

  Widget _buildHeaderButton(IconData icon, bool isDark, {bool hasBadge = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Stack(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: isDark ? AppTheme.slate800 : AppTheme.slate100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: isDark ? AppTheme.slate300 : AppTheme.slate700),
          ),
          if (hasBadge)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                height: 8,
                width: 8,
                decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(String name, String gpa, String credits, String streak, ColorScheme colorScheme, TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.gradientStart, AppTheme.gradientMiddle, AppTheme.gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.gradientStart.withValues(alpha: 0.35),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative elements
          Positioned(
            right: -30,
            bottom: -30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          Positioned(
            right: 20,
            top: -20,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Hi, $name!', style: textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
                  const SizedBox(width: 8),
                  const Text('👋', style: TextStyle(fontSize: 28)),
                ],
              ),
              const SizedBox(height: 6),
              const Text('Welcome back to your campus dashboard.', style: TextStyle(color: Colors.white70, fontSize: 15)),
              const SizedBox(height: 24),
              Row(
                children: [
                  _buildStatItem('GPA', gpa),
                  const SizedBox(width: 12),
                  _buildStatItem('Credits', credits),
                  const SizedBox(width: 12),
                  _buildStatItem('Streak', '$streak days'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String action, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(action, style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryItem(String label, String? imageUrl, IconData? icon, ColorScheme colorScheme, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppTheme.gradientStart, AppTheme.gradientMiddle],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Container(
                height: 60,
                width: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.slate100,
                  border: Border.all(color: Colors.white, width: 2),
                  image: imageUrl != null ? DecorationImage(image: NetworkImage(imageUrl), fit: BoxFit.cover) : null,
                ),
                child: icon != null ? Icon(icon, color: AppTheme.slate400, size: 24) : null,
              ),
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionItem(String title, String month, String day, String subtitle, IconData icon, ColorScheme colorScheme, TextTheme textTheme, bool isDark, {bool isOpacity = false}) {
    return Opacity(
      opacity: isOpacity ? 0.6 : 1.0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isDark ? AppTheme.slate800 : AppTheme.slate100, width: 1.5),
          boxShadow: isOpacity ? null : [
            BoxShadow(
              color: AppTheme.slate900.withValues(alpha: 0.04),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                gradient: isOpacity ? null : LinearGradient(
                  colors: [colorScheme.primary.withValues(alpha: 0.15), colorScheme.primary.withValues(alpha: 0.05)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                color: isOpacity ? (isDark ? AppTheme.slate800 : AppTheme.slate100) : null,
                borderRadius: BorderRadius.circular(16),
                border: isOpacity ? null : Border.all(color: colorScheme.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(month.toUpperCase(), style: TextStyle(color: isOpacity ? AppTheme.slate500 : colorScheme.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  Text(day, style: TextStyle(color: isOpacity ? AppTheme.slate500 : colorScheme.primary, fontSize: 22, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(icon == Icons.video_call ? Icons.schedule : Icons.location_on, size: 14, color: AppTheme.slate400),
                      const SizedBox(width: 4),
                      Text(subtitle, style: const TextStyle(color: AppTheme.slate500, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
            if (icon == Icons.video_call)
              Container(
                height: 40,
                width: 40,
                decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
                child: const Icon(Icons.video_call, color: Colors.white, size: 20),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIRecommendationsCard(List<Map<String, dynamic>> partners, ColorScheme colorScheme, TextTheme textTheme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark 
              ? [AppTheme.cardDark, AppTheme.slate800] 
              : [const Color(0xFFF0F4FF), const Color(0xFFE8EEFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.gradientStart.withValues(alpha: 0.15), AppTheme.gradientMiddle.withValues(alpha: 0.1)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colorScheme.primary.withValues(alpha: 0.2)),
                ),
                child: Icon(Icons.auto_awesome_rounded, color: colorScheme.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('AI Recommended Partners', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                  const Text('Based on shared courses and study habits', style: TextStyle(color: AppTheme.slate500, fontSize: 12)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: partners.map((p) => Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _buildPartnerCard(
                  p['name'] ?? 'Partner',
                  p['match'] ?? '90% Match',
                  p['url'] ?? 'https://images.unsplash.com/photo-1494790108377-be9c29b29330',
                  p['isPrimary'] ?? false,
                  colorScheme,
                  isDark,
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartnerCard(String name, String match, String url, bool isPrimary, ColorScheme colorScheme, bool isDark) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.slate800 : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isPrimary ? colorScheme.primary.withValues(alpha: 0.3) : (isDark ? AppTheme.slate700 : AppTheme.slate100)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isPrimary ? LinearGradient(colors: [AppTheme.gradientStart, AppTheme.gradientMiddle]) : null,
              border: isPrimary ? null : Border.all(color: AppTheme.slate300, width: 2),
            ),
            child: CircleAvatar(radius: 28, backgroundImage: NetworkImage(url)),
          ),
          const SizedBox(height: 12),
          Text(name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: isDark ? Colors.white : AppTheme.slate900), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(match, style: const TextStyle(color: AppTheme.slate400, fontSize: 10)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: isPrimary ? null : colorScheme.primary.withValues(alpha: 0.1),
                foregroundColor: isPrimary ? Colors.white : colorScheme.primary,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ).copyWith(
                backgroundColor: isPrimary ? WidgetStateProperty.all(Colors.transparent) : null,
              ),
              child: Ink(
                decoration: isPrimary ? BoxDecoration(
                  gradient: const LinearGradient(colors: [AppTheme.gradientStart, AppTheme.gradientMiddle]),
                  borderRadius: BorderRadius.circular(10),
                ) : null,
                child: Container(
                  alignment: Alignment.center,
                  child: const Text('Connect', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(bool isDark, ColorScheme colorScheme) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              height: 80,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: (isDark ? AppTheme.slate950 : Colors.white).withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: (isDark ? AppTheme.slate800 : AppTheme.slate200).withValues(alpha: 0.5), width: 1.5),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 30, offset: const Offset(0, 15)),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(Icons.home_rounded, 'Home', true, colorScheme, () {}),
                  _buildNavItem(Icons.dynamic_feed, 'Feed', false, colorScheme, () => Navigator.pushNamed(context, '/feed')),
                  _buildNavItem(Icons.group_rounded, 'Groups', false, colorScheme, () => Navigator.pushNamed(context, '/groups')),
                  _buildNavItem(Icons.calendar_month_rounded, 'Sessions', false, colorScheme, () => Navigator.pushNamed(context, '/schedule')),
                  _buildNavItem(Icons.account_circle_rounded, 'Profile', false, colorScheme, () => Navigator.pushNamed(context, '/profile')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, ColorScheme colorScheme, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isActive ? colorScheme.primary : AppTheme.slate400, size: 28),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: isActive ? colorScheme.primary : AppTheme.slate400, fontSize: 10, fontWeight: isActive ? FontWeight.bold : FontWeight.w500)),
        ],
      ),
    );
  }
}
