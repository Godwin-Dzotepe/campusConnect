import 'package:flutter/material.dart';
import 'package:campusconnect/theme.dart';

class SessionDetailScreen extends StatelessWidget {
  const SessionDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Study Session'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Session Details
                _buildTextField(label: 'Session Title', hint: 'e.g., CS101 Final Review'),
                const SizedBox(height: 16),
                _buildDropdown(label: 'Study Group', value: 'Advanced Algorithms Team', items: ['Advanced Algorithms Team', 'Intro to Psychology Study Hub', 'Calculus II Survivors', 'Create New Group...']),
                const SizedBox(height: 24),

                // Date & Time Picker
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.slate200),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.calendar_month, color: AppTheme.primary),
                          SizedBox(width: 8),
                          Text('Select Date & Time', style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Simple Calendar
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
                        ),
                        child: Column(
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(Icons.chevron_left),
                                Text('October 2023', style: TextStyle(fontWeight: FontWeight.bold)),
                                Icon(Icons.chevron_right),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('S', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                Text('M', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                Text('T', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                Text('W', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                Text('T', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                Text('F', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                Text('S', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Hardcoded Calendar Grid Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('24', style: TextStyle(color: Colors.grey)), // Prev month
                                const Text('25', style: TextStyle(color: Colors.grey)), 
                                const Text('26', style: TextStyle(color: Colors.grey)), 
                                const Text('27', style: TextStyle(color: Colors.grey)), 
                                TextButton(onPressed: () {}, child: const Text('1')),
                                TextButton(onPressed: () {}, child: const Text('2')),
                                TextButton(onPressed: () {}, child: const Text('3')),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 32, height: 32,
                                  decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(8)),
                                  child: const Center(child: Text('5', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                                ), // Selected
                                TextButton(onPressed: () {}, child: const Text('6')),
                                TextButton(onPressed: () {}, child: const Text('7')),
                                TextButton(onPressed: () {}, child: const Text('8')),
                                TextButton(onPressed: () {}, child: const Text('9')),
                                const Text('10', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)), // Today/Highlight
                                TextButton(onPressed: () {}, child: const Text('11')),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Time Scroller Mockup
                      Row(
                        children: [
                          _buildTimeScroller('Hour', '11'),
                          const SizedBox(width: 8),
                          _buildTimeScroller('Minute', '15'),
                          const SizedBox(width: 8),
                          _buildTimeScroller('AM/PM', 'PM'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Location Picker
                const Text('Location Type', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.slate600)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.05),
                          border: Border.all(color: AppTheme.primary, width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.location_on, color: AppTheme.primary),
                            SizedBox(width: 8),
                            Text('Physical', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.backgroundLight,
                          border: Border.all(color: AppTheme.slate200),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.videocam, color: Colors.grey),
                            SizedBox(width: 8),
                            Text('Virtual', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.apartment),
                    hintText: 'Library Floor 2, Room 204',
                  ),
                ),
                const SizedBox(height: 24),

                // Invited Participants
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Invited Participants', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.slate600)),
                    TextButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Add guests feature coming soon!')),
                        );
                      },
                      icon: const Icon(Icons.add_circle_outline, size: 16),
                      label: const Text('Add Guests'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 48,
                  child: Stack(
                    children: [
                      _buildAvatar('https://lh3.googleusercontent.com/aida-public/AB6AXuDIOODye7TE2ul-WldYUuOs_OEqmS-Iu9hWPmAILDzs10SOVX-c5h1MfeA0MWCg5vFo6LH5Zpdn-Yew1PFKge_8hgsa_JYGguc2XnE-lf1zSWIKzCMxPrz6jDV-oJjmNdHToXVmhp1wlbjy1F3BzegeOtFSIqkutPf3O_4gUmagRt7JsuzoQpcb1E3Ln4ec6A5x-ZJV1bJbO6ddN75pTDFayd5s3jZj9bGGFgmYK5ZoA370_ZbNPXvVx_ctwiHJyOvnFL5kj2_pVgI', 0),
                      _buildAvatar('https://lh3.googleusercontent.com/aida-public/AB6AXuDrUaaMCUddJTY8D6WYe4qDSGvbkUD5Nbbk_PWX1fqh_PqUS4a8_fAMEM-TWD451eISuyx0J4AYGx_YfMENPR1mi1T5TwHXzmRZLtgB-zRPLqgeCOfouq0Ex02WYKF6CxWniJzMynbRWvnzrtJ4wE2XsExistEtJXfRA_ETk-duXGLsYgVnvCOBlM8eqluyxKGleOYhf9M5wYZPQXW-rWmPfsQObezIjl7d6Kg7svCtlqjAWqkh0vHwYPJwwHBLee-0cGmeh4IgUvM', 30),
                      _buildAvatar('https://lh3.googleusercontent.com/aida-public/AB6AXuDQg6dHhM6yNFizScAeL4doWyLKkncfD0aGxOjtt_RGvCMCE0JB5YfdYm-lYzDpK-Lh7C6NlWNVaVDJkKQFtRsAcBidkAjKVj6U78QQjyGbQmkEycO8hiML744p0Ldpmoc0xXpRnEpP2UCaFEl8PVv4EOubCaBZt3b-9rD08I24hXyW1w6_-IMwR0Mmsjq5erujqc6Cydzv7wtDv_hpJ4qOqdnIzhashltHE8OuTPDlWrPeyPgwbz55xOl71jUJ4GBVH6gH8ENm7bU', 60),
                      Positioned(
                        left: 90,
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: AppTheme.backgroundLight,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Center(child: Text('+8', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.primary.withOpacity(0.1)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: AppTheme.primary, size: 16),
                      SizedBox(width: 8),
                      Text('Invited members will receive a notification to RSVP.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Bottom Bar
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppTheme.slate200)),
              ),
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Study session created successfully!')),
                  );
                  Navigator.pop(context);
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.send),
                    SizedBox(width: 8),
                    Text('Create Study Session'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({required String label, required String hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.slate600)),
        const SizedBox(height: 6),
        TextFormField(
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  Widget _buildDropdown({required String label, required String value, required List<String> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.slate600)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: value,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) {},
        ),
      ],
    );
  }

  Widget _buildTimeScroller(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(String url, double left) {
    return Positioned(
      left: left,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: CircleAvatar(
          backgroundImage: NetworkImage(url),
          radius: 18,
        ),
      ),
    );
  }
}
