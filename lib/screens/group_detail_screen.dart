import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:campusconnect/theme.dart';

class GroupDetailScreen extends StatefulWidget {
  const GroupDetailScreen({super.key});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'resource',
            onPressed: () {},
            label: Text('Add Resource', style: TextStyle(color: isDark ? Colors.white : AppTheme.slate700, fontWeight: FontWeight.bold, fontSize: 13)),
            icon: Icon(Icons.add, color: isDark ? Colors.white : AppTheme.slate700),
            backgroundColor: isDark ? AppTheme.slate900 : Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30), side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.1))),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'call',
            onPressed: () {},
            label: const Text('Start a Call', style: TextStyle(fontWeight: FontWeight.bold)),
            icon: const Icon(Icons.video_call),
            backgroundColor: colorScheme.primary,
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          const SizedBox(height: 80), // Space for bottom nav
        ],
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              pinned: true,
              floating: true,
              backgroundColor: theme.scaffoldBackgroundColor.withValues(alpha: 0.8),
              elevation: 0,
              flexibleSpace: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(color: Colors.transparent),
                ),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
              centerTitle: true,
              title: Text('CS101: Data Structures', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              actions: [
                IconButton(icon: const Icon(Icons.search), onPressed: () {}),
                IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(color: colorScheme.primary.withValues(alpha: 0.1), height: 1),
              ),
            ),
            SliverToBoxAdapter(
              child: _buildGroupHeader(isDark, colorScheme, textTheme),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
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
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            const Center(child: Text('Chat View')),
            _buildResourcesTab(isDark, colorScheme, textTheme),
            const Center(child: Text('Sessions View')),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(isDark, colorScheme),
    );
  }

  Widget _buildGroupHeader(bool isDark, ColorScheme colorScheme, TextTheme textTheme) {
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
              image: const DecorationImage(
                image: NetworkImage('https://images.unsplash.com/photo-1517694712202-14dd9538aa97?auto=format&fit=crop&q=80&w=200'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CS101: Data Structures', style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -0.5)),
                Text("Professor Smith's Study Group", style: TextStyle(color: AppTheme.slate500, fontSize: 14, fontWeight: FontWeight.w500)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildAvatarStack(),
                    const SizedBox(width: 8),
                    Text('156 MEMBERS • ACTIVE NOW', style: TextStyle(color: colorScheme.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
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
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildSectionHeader('Shared Resources', 'View All', textTheme),
        const SizedBox(height: 16),
        _buildResourceCard('Week 4: Binary Trees.pdf', '2.4 MB • Uploaded by Alex J.', Icons.picture_as_pdf, Colors.red, isDark, colorScheme),
        _buildResourceCard('GeeksForGeeks - AVL Rotations', 'External Link • Shared by Maria K.', Icons.link, Colors.blue, isDark, colorScheme, isLink: true),
        _buildResourceCard('Final Exam Study Guide.docx', '1.1 MB • Uploaded by Sarah L.', Icons.description, Colors.green, isDark, colorScheme),
        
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
              _buildMemberItem('Chris P.', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&q=80&w=100', false, colorScheme),
            ],
          ),
        ),
      ],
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

  Widget _buildBottomNav(bool isDark, ColorScheme colorScheme) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: (isDark ? AppTheme.slate950 : Colors.white).withValues(alpha: 0.95),
        border: Border(top: BorderSide(color: colorScheme.primary.withValues(alpha: 0.1))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home_outlined, 'HOME'),
          _buildNavItem(Icons.groups, 'GROUPS', isActive: true, colorScheme: colorScheme),
          _buildNavItem(Icons.library_books_outlined, 'LIBRARY'),
          _buildNavItem(Icons.person_outline, 'PROFILE'),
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

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _SliverAppBarDelegate(this.child);

  @override
  double get minExtent => 50;
  @override
  double get maxExtent => 50;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}

