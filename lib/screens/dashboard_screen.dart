import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:campusconnect/theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        onTap: (index) {
          if (index == 1) Navigator.pushNamed(context, '/groups'); // Groups
          if (index == 2) Navigator.pushNamed(context, '/schedule'); // Calendar/Sessions
          if (index == 3) Navigator.pushNamed(context, '/profile'); // Profile
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Groups'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'Calendar'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            floating: true,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.school, color: AppTheme.primary, size: 20),
                ),
                const SizedBox(width: 8),
                const Text('CampusConnect', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ],
            automaticallyImplyLeading: false,
          ),

          // Greeting Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: StreamBuilder<DocumentSnapshot>(
                stream: user != null
                    ? FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots()
                    : const Stream.empty(),
                builder: (context, snapshot) {
                  String name = 'there';
                  String school = '';
                  String department = '';
                  if (snapshot.hasData && snapshot.data!.exists) {
                    final data = snapshot.data!.data() as Map<String, dynamic>;
                    name = data['name'] ?? 'there';
                    school = data['school'] ?? '';
                    department = data['department'] ?? '';
                  }
                  return Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.primary, width: 2),
                          color: AppTheme.primary.withOpacity(0.1),
                        ),
                        child: const Icon(Icons.person, size: 40, color: AppTheme.primary),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hi, $name!',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                            if (school.isNotEmpty)
                              Text(
                                school,
                                style: const TextStyle(color: Colors.grey),
                              ),
                            if (department.isNotEmpty)
                              Text(
                                department,
                                style: const TextStyle(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          // Upcoming Sessions Title
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Upcoming Sessions',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  TextButton(onPressed: () {}, child: const Text('See all')),
                ],
              ),
            ),
          ),

          // Upcoming Sessions List (Horizontal)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 220,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                children: [
                  _buildSessionCard(
                    title: 'CS101: Data Structures',
                    time: 'Today, 4:00 PM',
                    location: 'Main Library, Room 302',
                    imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuBRVNUWJiL49WrVy66y6hR83BjOo6iTy69Cso1bP9rkbcA5FdFz2TkPPkKo-okvqL8Ug24-Tntv70zRQ1tXzaIlBvbHau4piAHGH40qr5WDaWzLkKqXGQw0FwIb10oS1qwQ7TObsTmmGFAkAroFcZD3M7g-nj45xn6LWzr-YcXv6qbSnzZimj3OZFQSqoEmp0xQiFJTUyqAtVZ6WJhHO-tuWvL4yykH3rrtPbaNli4sHiycEcszLAdyajGrsR4eJ5urSfvZwX7pqq8',
                    icon: Icons.location_on,
                  ),
                  const SizedBox(width: 16),
                  _buildSessionCard(
                    title: 'ECON202: Macroeconomics',
                    time: 'Tomorrow, 2:30 PM',
                    location: 'Zoom Meeting',
                    imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCZNnNVsJExZSuCQnGnLvA-TDp6-iIWYfINsdT1g-AB9S6UHvzAFpl5T0j-bet6EmdTiSACBDHIbm_-K5F7UfpQeBf5gajycoQ9TSNmR5WYrk5tzAYPbyuAjkPLqYw9tQmTQQy8hEVmkb-5TrGK31J5ky3ZF9y5fSUXcyx02DqYxlmj2l1NnBXV2BdEb3e0gnTubPqJI5pZMdqqqOrQsK9d5Qgr3TrxvxpqWM3ntvBe9fFq6A18YYsQXhgxHuEpxU1Pdw2nRqge8Lg',
                    icon: Icons.videocam,
                  ),
                ],
              ),
            ),
          ),

          // My Study Groups
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'My Study Groups',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildStudyGroupItem('CS', 'CS101: Intro to Java', '12 Active Members', AppTheme.primary, Colors.blue[50]!),
                  const SizedBox(height: 12),
                  _buildStudyGroupItem('EC', 'ECON202: Global Markets', '8 Active Members', Colors.green, Colors.green[50]!),
                  const SizedBox(height: 12),
                  _buildStudyGroupItem('MA', 'MATH301: Calculus III', '5 Active Members', Colors.orange, Colors.orange[50]!),
                ],
              ),
            ),
          ),

          // AI Recommendations
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, color: AppTheme.primary),
                      SizedBox(width: 8),
                      Text(
                        'AI Recommendations',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primary.withOpacity(0.05),
                          AppTheme.primary.withOpacity(0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Based on your CS101 progress, we think these students would be great study partners:',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildRecommendationItem('Sarah J.', '98% Match', 'https://lh3.googleusercontent.com/aida-public/AB6AXuBuQKFUsb9D4WMxLngR5UOvf5wfgpU48YsaLbZyidIUPVHTDsfm7giQ5DZxXiHsjFA4j1zZj1HGzQVMjKGmafrZL8Nkgrzm9IO8cX5fl7Qo1vSG0x8kaGaPIy3gmupjpMUChRuN_mb8q4EzUcNBspHPDgAdqx8hqRwQpQGm_j71ugLP-KbIR_WybIz14Aget1lO01NzaudQS02PGL7vMkwn-l2MTLFLjl_dTBc3qs0VGXt9xOr0HLr8ICSEPJGB4VkD_Dt5xokKn0g'),
                              const SizedBox(width: 16),
                              _buildRecommendationItem('David K.', '92% Match', 'https://lh3.googleusercontent.com/aida-public/AB6AXuDwUtjUxzgsAPe15E-6Nlsqs5wWF_wlWO7LW9d_LvGOAwYvaROTgXXM53J7EHp5O1DEGOpM2E2vPcvLGTqqf2KeB80OyIHmsywlxnyCJneAW7T3RmWE8D42wFQA9VKMQJo57C6g8NeA14oC8a1dYsHMxvFqefOA_s8cBBBcDOCISHCmjKYuoEzXslGd8QkOmLV-nagxI0JWJL_4F96rmHuuzgQHqajKyRaCKD5lA4ubO_GLuEROUMZgIQZrMfMqFl4FP_7SaiW_k5c'),
                              const SizedBox(width: 16),
                              _buildRecommendationItem('Maria R.', '89% Match', 'https://lh3.googleusercontent.com/aida-public/AB6AXuCCDKnkGtBbDJCyjCDoHFsiMFNHkkQ94igp8nKgglIpUVl3ChGs2Gn_lO46e_qleUPdqC0l5ifMl0X8CUTTYHkAnkAVFhT8onsxBO2w_QvD97-Cj9Ji0LrmRrJRwH3dKnGtiI2B5jNBhCNCBXSCYaHGUCJ1C0yCgBt5MqapbzfR0AT_AvLCqfJGve1t9HmVlMa9VNjqQIS7FN8q0PUgVdObmPOLwZECbJ8O61wp1oP8TtX4YpILf05s8dA7tiJvSZzajb3_ta3KGXg'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {},
                            child: const Text('Find Study Partners'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
  }

  Widget _buildSessionCard({
    required String title,
    required String time,
    required String location,
    required String imageUrl,
    required IconData icon,
  }) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.slate200),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              image: DecorationImage(
                image: NetworkImage(imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 16, color: AppTheme.primary),
                    const SizedBox(width: 4),
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(icon, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      location,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudyGroupItem(String code, String name, String members, Color color, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.slate200),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                code,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(members, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(String name, String match, String imageUrl) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black12)],
            image: DecorationImage(
              image: NetworkImage(imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        Text(match, style: const TextStyle(fontSize: 10, color: AppTheme.primary, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
