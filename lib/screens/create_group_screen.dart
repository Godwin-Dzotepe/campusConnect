import 'package:flutter/material.dart';
import 'package:campusconnect/theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:campusconnect/services/database_service.dart';
import 'package:campusconnect/screens/chat_screen.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  String _privacy = 'public';
  bool _isCreating = false;
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _topicController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _topicController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Study Group'),
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: colorScheme.primary.withValues(alpha: 0.1),
            height: 1,
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Group Details Section
                _buildSectionLabel('GROUP DETAILS'),
                const SizedBox(height: 8),
                Text(
                  'Fill in the basic information to help others find your group.',
                  style: textTheme.bodySmall?.copyWith(
                    color: isDark ? AppTheme.slate400 : AppTheme.slate500,
                  ),
                ),
                const SizedBox(height: 24),
                
                _buildFieldLabel('Group Name'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _nameController,
                  hint: 'e.g. Finals Prep - Biology 101',
                ),
                const SizedBox(height: 20),
                
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel('Course Code'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _codeController,
                            hint: 'BIO101',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel('Topic'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _topicController,
                            hint: 'Cellular Biology',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                _buildFieldLabel('Description'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _descriptionController,
                  hint: 'What is this group about? Mention meeting times, goals, or prerequisites...',
                  maxLines: 4,
                ),

                const SizedBox(height: 32),
                Divider(color: isDark ? AppTheme.slate800 : AppTheme.slate200),
                const SizedBox(height: 32),

                // Privacy Settings Section
                _buildSectionLabel('PRIVACY SETTINGS'),
                const SizedBox(height: 8),
                Text(
                  'Control who can see and join your study sessions.',
                  style: textTheme.bodySmall?.copyWith(
                    color: isDark ? AppTheme.slate400 : AppTheme.slate500,
                  ),
                ),
                const SizedBox(height: 24),

                _buildPrivacyCard(
                  value: 'public',
                  icon: Icons.public_rounded,
                  title: 'Public Group',
                  subtitle: 'Anyone can discover and join this group instantly.',
                ),
                const SizedBox(height: 16),
                _buildPrivacyCard(
                  value: 'private',
                  icon: Icons.lock_rounded,
                  title: 'Private Group',
                  subtitle: 'Membership requires an invite or approval from an admin.',
                ),

                const SizedBox(height: 48),

                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _isCreating ? null : _createGroup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                      shadowColor: colorScheme.primary.withValues(alpha: 0.3),
                    ),
                    child: _isCreating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text(
                            'Create Group',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'By creating a group, you agree to our Community Guidelines.',
                    style: textTheme.bodySmall?.copyWith(color: AppTheme.slate500),
                  ),
                ),
                const SizedBox(height: 48),
                
                // Footer
                _buildFooter(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _createGroup() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final name = _nameController.text.trim();
    final code = _codeController.text.trim();
    final topic = _topicController.text.trim();
    final description = _descriptionController.text.trim();

    if (name.isEmpty || topic.isEmpty || description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill group name, topic, and description')),
      );
      return;
    }

    setState(() => _isCreating = true);
    try {
      final meDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final me = meDoc.data();
      if (me == null) {
        throw Exception('Profile missing. Complete your profile first.');
      }

      final groupId = await DatabaseService(uid: user.uid).createDepartmentGroup(
        name: name,
        description: description,
        topic: topic,
        courseCode: code,
        privacy: _privacy,
        creator: me,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(groupId: groupId, groupName: name),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create group: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isCreating = false);
      }
    }
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: AppTheme.primary,
        fontWeight: FontWeight.w900,
        fontSize: 12,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 15,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppTheme.slate400),
        filled: true,
        fillColor: isDark ? AppTheme.slate900 : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: isDark ? AppTheme.slate700 : AppTheme.slate300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: isDark ? AppTheme.slate700 : AppTheme.slate300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.primary, width: 2),
        ),
      ),
    );
  }

  Widget _buildPrivacyCard({
    required String value,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _privacy == value;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => setState(() => _privacy = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected 
              ? colorScheme.primary.withValues(alpha: 0.05) 
              : (isDark ? AppTheme.slate900.withValues(alpha: 0.3) : Colors.transparent),
          border: Border.all(
            color: isSelected ? colorScheme.primary : (isDark ? AppTheme.slate700 : AppTheme.slate300),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: RadioGroup<String>(
          groupValue: _privacy,
          onChanged: (v) => setState(() => _privacy = v ?? _privacy),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Radio<String>(
                value: value,
                activeColor: colorScheme.primary,
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, size: 18, color: isSelected ? colorScheme.primary : AppTheme.slate500),
                        const SizedBox(width: 8),
                        Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: isDark ? AppTheme.slate400 : AppTheme.slate500,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      children: [
        const Divider(),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildFooterLink('Help Center', () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Help Center will be available soon.')),
              );
            }),
            _buildFooterSeparator(),
            _buildFooterLink('Safety Tips', () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Safety Tip: Never share personal passwords in chat.')),
              );
            }),
            _buildFooterSeparator(),
            _buildFooterLink('Terms', () => Navigator.pushNamed(context, '/terms')),
          ],
        ),
        const SizedBox(height: 24),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Image.network(
                'https://images.unsplash.com/photo-1523240715630-9918c1381942?auto=format&fit=crop&q=80&w=1000',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                color: Colors.black.withValues(alpha: 0.2),
                colorBlendMode: BlendMode.darken,
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildFooterLink(String label, VoidCallback onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppTheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
      ),
    );
  }

  Widget _buildFooterSeparator() {
    return Container(
      width: 4,
      height: 4,
      decoration: const BoxDecoration(
        color: AppTheme.slate400,
        shape: BoxShape.circle,
      ),
    );
  }
}

