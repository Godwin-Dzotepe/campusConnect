import 'package:flutter/material.dart';
import 'package:campusconnect/theme.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  String _privacy = 'public';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Study Group'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Group Details Section
            const Text(
              'GROUP DETAILS',
              style: TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Fill in the basic information to help others find your group.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            
            _buildTextField(label: 'Group Name', hint: 'e.g. Finals Prep - Biology 101'),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(child: _buildTextField(label: 'Course Code', hint: 'BIO101')),
                const SizedBox(width: 16),
                Expanded(child: _buildTextField(label: 'Topic', hint: 'Cellular Biology')),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildTextField(
              label: 'Description',
              hint: 'What is this group about? Mention meeting times, goals, or prerequisites...',
              maxLines: 4,
            ),

            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 32),

            // Privacy Settings Section
            const Text(
              'PRIVACY SETTINGS',
              style: TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Control who can see and join your study sessions.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            _buildPrivacyOption(
              value: 'public',
              icon: Icons.public,
              title: 'Public Group',
              subtitle: 'Anyone can discover and join this group instantly.',
            ),
            const SizedBox(height: 16),
            _buildPrivacyOption(
              value: 'private',
              icon: Icons.lock,
              title: 'Private Group',
              subtitle: 'Membership requires an invite or approval from an admin.',
            ),

            const SizedBox(height: 48),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  // Handle creation logic
                  Navigator.pop(context);
                },
                child: const Text('Create Group'),
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'By creating a group, you agree to our Community Guidelines.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
            const SizedBox(height: 32),
            
            // Image Decoration
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuA-4de7p_W7eYFdavUPxVgRWdN4iPMXcdjNdTbW1CgUbN6pwBGmu5MpHW0ZehwFmdJhMBKumRhTHwjDRSP6TU9q9o7glEDnfGdKZq2hffdu8ufQxb-V6XZLJvCHO29K8kLFBDkzPgcVjl3K07ktl6lp-8xFmt28EdRJRmkzNh5cPce9VMT0YgG-qwxO_nREcqIhR_wJTAqSDx_EDJIxqOetNb3cM-760OLGAjeUdrsO10BHvdsrlbUSd2l6Ev0GkBF8buc6uJhjt-U'
                  ),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(Colors.black12, BlendMode.darken),
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [Colors.transparent, AppTheme.backgroundLight.withOpacity(0.8)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({required String label, required String hint, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.slate600)),
        const SizedBox(height: 8),
        TextFormField(
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppTheme.slate400),
          ),
        ),
      ],
    );
  }

  Widget _buildPrivacyOption({
    required String value,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _privacy == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _privacy = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary.withOpacity(0.05) : Colors.transparent,
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.slate200,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Radio(
              value: value,
              groupValue: _privacy,
              onChanged: (v) {
                setState(() {
                  _privacy = v as String;
                });
              },
              activeColor: AppTheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 20, color: AppTheme.slate900),
                      const SizedBox(width: 8),
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
