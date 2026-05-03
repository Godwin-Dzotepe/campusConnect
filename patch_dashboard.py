import re

with open('lib/screens/dashboard_screen_old.dart', 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Imports
content = content.replace("import 'package:campusconnect/services/database_service.dart';", "import 'package:campusconnect/services/mysql_service.dart';\nimport 'package:campusconnect/services/socket_service.dart';")

# 2. State vars
content = content.replace("late final DatabaseService _dbService;", "late final MySqlService _mysqlService;\n  final SocketService _socket = SocketService();")
content = content.replace("_dbService = DatabaseService(uid: user?.uid);", "_mysqlService = MySqlService(uid: user?.uid);")
content = content.replace("await _dbService.repairUser();\n      await SeedService.seedInitialDataIfEmpty(user!.uid);", "_socket.registerUser(user!.uid);\n      await SeedService.seedInitialDataIfEmpty(user!.uid);")

# 3. Welcome Section
old_welcome = """                  child: StreamBuilder<DocumentSnapshot>(
                    stream: user != null
                        ? FirebaseFirestore.instance.collection('users').doc(user!.uid).snapshots()
                        : const Stream.empty(),
                    builder: (context, snapshot) {
                      String name = 'Student';
                      String gpa = '3.8';
                      String credits = '0';
                      String streak = '0';

                      if (snapshot.hasData && snapshot.data!.exists) {
                        final data = snapshot.data!.data() as Map<String, dynamic>;"""
new_welcome = """                  child: FutureBuilder<Map<String, dynamic>?>(
                    future: _mysqlService.getUserData(),
                    builder: (context, snapshot) {
                      String name = 'Student';
                      String gpa = '3.8';
                      String credits = '0';
                      String streak = '0';

                      if (snapshot.connectionState == ConnectionState.done && snapshot.data != null) {
                        final data = snapshot.data!;"""
content = content.replace(old_welcome, new_welcome)

# 4. Groups section
old_groups = """                      child: StreamBuilder<QuerySnapshot>(
                        stream: _dbService.groups,
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          
                          final groups = snapshot.data!.docs;
                          
                          return ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            children: [
                              _buildStoryItem('Join New', null, Icons.add, colorScheme, onTap: () => Navigator.pushNamed(context, '/create-group')),
                              ...groups.map((doc) {
                                final data = doc.data() as Map<String, dynamic>;
                                return _buildStoryItem(
                                  data['name'] ?? 'Group',
                                  data['imageUrl'],
                                  null,
                                  colorScheme,
                                  onTap: () => Navigator.pushNamed(context, '/group-detail', arguments: doc.id),
                                );
                              }),"""
new_groups = """                      child: FutureBuilder<List<dynamic>>(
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
                              }),"""
content = content.replace(old_groups, new_groups)

# 5. Sessions section
old_sessions = """                sliver: StreamBuilder<QuerySnapshot>(
                  stream: _dbService.sessions,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
                    }
                    
                    final sessions = snapshot.data!.docs;"""
new_sessions = """                sliver: FutureBuilder<List<dynamic>>(
                  future: _mysqlService.getSessions(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
                    }
                    
                    final sessions = snapshot.data ?? [];"""
content = content.replace(old_sessions, new_sessions)

old_session_item = """                        (context, index) {
                          final doc = sessions[index];
                          final data = doc.data() as Map<String, dynamic>;
                          return Padding("""
new_session_item = """                        (context, index) {
                          final data = sessions[index];
                          return Padding("""
content = content.replace(old_session_item, new_session_item)

content = content.replace("data['isVideoCall'] == true ? Icons.video_call : Icons.location_on", "data['isVideoCall'] == true || data['isVideoCall'] == 1 ? Icons.video_call : Icons.location_on")

# 6. Bottom nav
old_nav = """              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(Icons.home_rounded, 'Home', true, colorScheme, () {}),
                  _buildNavItem(Icons.group_rounded, 'Groups', false, colorScheme, () => Navigator.pushNamed(context, '/groups')),
                  _buildNavItem(Icons.calendar_month_rounded, 'Sessions', false, colorScheme, () => Navigator.pushNamed(context, '/schedule')),
                  _buildNavItem(Icons.account_circle_rounded, 'Profile', false, colorScheme, () => Navigator.pushNamed(context, '/profile')),
                ],
              ),"""
new_nav = """              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(Icons.home_rounded, 'Home', true, colorScheme, () {}),
                  _buildNavItem(Icons.dynamic_feed, 'Feed', false, colorScheme, () => Navigator.pushNamed(context, '/feed')),
                  _buildNavItem(Icons.group_rounded, 'Groups', false, colorScheme, () => Navigator.pushNamed(context, '/groups')),
                  _buildNavItem(Icons.calendar_month_rounded, 'Sessions', false, colorScheme, () => Navigator.pushNamed(context, '/schedule')),
                  _buildNavItem(Icons.account_circle_rounded, 'Profile', false, colorScheme, () => Navigator.pushNamed(context, '/profile')),
                ],
              ),"""
content = content.replace(old_nav, new_nav)

with open('lib/screens/dashboard_screen.dart', 'w', encoding='utf-8') as f:
    f.write(content)
