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
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'resource',
            onPressed: () {},
            label: const Text('Add Resource', style: TextStyle(color: AppTheme.slate900)),
            icon: const Icon(Icons.add, color: AppTheme.slate900),
            backgroundColor: Colors.white,
          ),
          const SizedBox(height: 16),
          FloatingActionButton.extended(
            heroTag: 'call',
            onPressed: () {},
            label: const Text('Start a Call'),
            icon: const Icon(Icons.video_call),
            backgroundColor: AppTheme.primary,
          ),
        ],
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              title: const Text('CS101: Data Structures'),
              actions: [
                IconButton(icon: const Icon(Icons.search), onPressed: () {}),
                IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
              ],
              pinned: true,
              forceElevated: innerBoxIsScrolled,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        image: const DecorationImage(
                          image: NetworkImage('https://lh3.googleusercontent.com/aida-public/AB6AXuDffDZA6AdVLODhPVhkVEtHnXufgJWTGdsuOisBF1Ei61DxnxomNGm9nbTj9KAB9dDCIeHwYdGj3GugsQGjbsZzcrtTLEy-Zs51-awRLt5v6NcX0jpUVzuNNUjuYtlHXznyYlBJtfFHXg-o4YzyMEV6CgIiMDvQ3ivp2NXFvevzSKnEdHWGGO51Xd0kEeyLB-w5T5cYpw3sDesLoJNhxCiYyWYcGyZo1x6KtSlp5YlIZ3LlgHgTv1kQeHE8m4XZYCtVnNz7tT_UM7c'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'CS101: Data Structures',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const Text(
                            "Professor Smith's Study Group",
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              SizedBox(
                                width: 70,
                                height: 24,
                                child: Stack(
                                  children: [
                                    _buildMemberAvatar('https://lh3.googleusercontent.com/aida-public/AB6AXuCzsCAGm7CfeFpLxPiMw-IWlYEZ5ZoHaw6MG4sQ3vqHVxmp7FfXzHTUgL9mtAyeb1RbvfAEq_Tgzr-KSlvb34onW-9bXSMgUMJXyXGuMPtNUnDMABVUqQ-_guZRpeRXZWebzY5eplMTZH-dpeYbcM0PSZQ089gfpsN3OTIcntVzLWu6GONmGxDQWZhTIoT1rx0FILEKWuJP23Bp9ACTaeJwU-5iNl_aTOZVDCh6cs2C4bjWGCtGAxpix_-AHEKwKhbpioYqeKKsdAM', 0),
                                    _buildMemberAvatar('https://lh3.googleusercontent.com/aida-public/AB6AXuC1Tt1MOLeZKBr5T8BmRHgCUE_Q_5qtCUeB8pbZBCjfFumU-ad-Qdl7Ywwt4quirl46WLaZNTHkw-Cakv6lRplUbac-87fA63HFF58IOmvNjXZoIJNbmmlEkb0mrPuEsBi7GchBnEPFzKrcvOuFDrYka3L0Hgk2ZDBtuoN-37QVnca9o-y_OgOD4PKuXQFPiVMEz6Q1ir0XHke-iM2flYPVHXpYyO4o-dlMIddVfvw0SUBIALrO-NEIl6DJutZi4uFFJTIJA9-nL0g', 15),
                                    _buildMemberAvatar('https://lh3.googleusercontent.com/aida-public/AB6AXuCbVOaVI5lHIBosfE5udXce1SM1nSOx0rwTyYbv1yN0-yX0Bi21TVTMinkXitWLx89bfetiNoeybRzOurYb_Bi9slBFMCzA94nuJxcix1U8l-YE7GqeMENojRHDtcW6ohTAV0S9twCNMvShj-eO9tMTReuj3brnNadNzqM7e7HGXs-aYSBKfLdYqhRpn0cSlz3t4DWMWNIJ5GIXvS2Bli6ZiQkpA-KjK0YXnygJ09XmiF_sgGEHT7KnkWoj9GNC0hcLCOPJXHDZ67k', 30),
                                  ],
                                ),
                              ),
                              const Text(
                                '156 Members • Active now',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primary),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  indicatorColor: AppTheme.primary,
                  labelColor: AppTheme.primary,
                  unselectedLabelColor: Colors.grey,
                  tabs: const [
                    Tab(text: 'Chat'),
                    Tab(text: 'Resources'),
                    Tab(text: 'Sessions'),
                  ],
                ),
              ),
              pinned: true,
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            const Center(child: Text('Chat View Placeholder')), // Re-use ChatScreen logic here in real app
            _buildResourcesTab(),
            const Center(child: Text('Sessions View Placeholder')),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberAvatar(String url, double left) {
    return Positioned(
      left: left,
      child: CircleAvatar(
        radius: 12,
        backgroundImage: NetworkImage(url),
      ),
    );
  }

  Widget _buildResourcesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Shared Resources', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('View All', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 16),
        _buildResourceItem(Icons.picture_as_pdf, Colors.red, 'Week 4: Binary Trees.pdf', '2.4 MB • Uploaded by Alex J.', Icons.download),
        _buildResourceItem(Icons.link, Colors.blue, 'GeeksForGeeks - AVL Rotations', 'External Link • Shared by Maria K.', Icons.open_in_new),
        _buildResourceItem(Icons.description, Colors.green, 'Final Exam Study Guide.docx', '1.1 MB • Uploaded by Sarah L.', Icons.download),
        
        const SizedBox(height: 24),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Active Members', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Row(
              children: [
                Container(
                  width: 8, height: 8,
                  decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                ),
                const SizedBox(width: 4),
                const Text('12 Online', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildActiveMember('Alex J.', 'https://lh3.googleusercontent.com/aida-public/AB6AXuCTzVCLshcndlbCbd95sAUBIMsxxnU5c09e9WTgAQJKsN1MBvFxl6NN6O3M9vkvZ38qg6qOxJN6CDnkM9bN5k7NzezU9Kxy-PEdsK7Y6RFBhRJov7ZOzfjmdsh4PmEjFlpaNUiJg48xLr831x0DQ2Bk9wxEtmlTILwcc3jw_BJCYv1AvoX6v6v8Yy6OwKHmm_aKj72QfFBayxxcmch1QyeoVUyvLis0z68hm5mcRqsqxoxyE28xgS5MfxPK4jNM1khlvch4_hgb1VY'),
              _buildActiveMember('Sarah L.', 'https://lh3.googleusercontent.com/aida-public/AB6AXuCMjHvzkwwz1XA_AGObb-TDFEZpN2GbYFOFQML3ZLHqkay-Ud11NBF97VKetVxm7nom1LcSuxDIzqebRZOWZ9stgoZHQAbWywqeOr6qGcLCJST4qSjDbe_w4BGM-wI9sxYxLrzUpxTpfWltf8ryFcVXWGsFcmKcdsNs3IwnS-6Sa3IHGCuu23bEKUO1F7mufn0adXGXO3QshU2DG7WP71x02d0K2JtEBRPc7UQDJezF-Eo_5yxxew8HudixxQhwoGdBDxVtGeYXJrQ'),
              _buildActiveMember('Mike T.', 'https://lh3.googleusercontent.com/aida-public/AB6AXuD97pEDNp-Vtna7Ae-1J4vgOdsc_SA0ZJm9EB4tg4yi43ov-QKovylIbC0P1CANqmI2-4lRscyqB6GcPf6Qi52UaQzGpLT5yT8du4VGogbbflv59ubIGxR21RXvsiclloYvZGo1PgAAfTD0SEzubZnlUtqY31wRh6zOTklRnLKLS47O0bW-CUm2MKFf2EM0ykucIn_8Sg-xv4slsfBZA9gspifT1R4CDhyQ2MdSHViDuaL9bV_kOwbxnbTppHLPcAkOHWMhemPANWw'),
              _buildActiveMember('Jordan B.', 'https://lh3.googleusercontent.com/aida-public/AB6AXuDAPTG_aCJTySi4jbEVqu3AzpTayKW_Eucv-wfYKOSlop79pEPv8m1Lc6oD608nNGItfa5Xoh1Zqicog8GEc-N2z_XoXIJohFqcUvN52cNv9xZs96vG7S28NGvuvq2c_h2f9kXvp8xnZt9gAyIrNO0oWmR1jAGfAciKDep4kLpR5DJkXC7q8ouae26HXzEzpfdz7lCWjt1iGqObx-HQQmO7F-lJwTFcTtk4gRtXRYD3MtS4GED64xpAAHUqqV01qzn8NvY1NO_RdDE'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResourceItem(IconData icon, Color color, String title, String subtitle, IconData actionIcon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.slate200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(actionIcon, color: AppTheme.primary, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveMember(String name, String url) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primary, width: 2),
            ),
            child: CircleAvatar(
              radius: 24,
              backgroundImage: NetworkImage(url),
            ),
          ),
          const SizedBox(height: 4),
          Text(name, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height + 16;
  @override
  double get maxExtent => _tabBar.preferredSize.height + 16;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
