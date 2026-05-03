import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:campusconnect/theme.dart';
import 'package:campusconnect/services/database_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.currentThemeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode currentThemeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _schoolController = TextEditingController();
  final TextEditingController _departmentController = TextEditingController();
  final TextEditingController _interestsController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _skillsController = TextEditingController();
  final TextEditingController _lookingForController = TextEditingController();
  
  String? profileImageUrl;
  String? year;
  int _profileImageVersion = 0;
  
  bool _isLoading = true;
  bool _isSaving = false;
  Uint8List? _imageBytes;
  final ImagePicker _picker = ImagePicker();
  bool _notificationsEnabled = true;
  bool _profileVisible = true;

  final List<String> _yearOptions = ['Freshman', 'Sophomore', 'Junior', 'Senior'];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _schoolController.dispose();
    _departmentController.dispose();
    _interestsController.dispose();
    _bioController.dispose();
    _skillsController.dispose();
    _lookingForController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    if (user == null) {
      debugPrint('ProfileScreen: No user logged in');
      setState(() => _isLoading = false);
      return;
    }
    
    debugPrint('ProfileScreen: Loading user data for uid: ${user!.uid}');
    
    try {
      final dbService = DatabaseService(uid: user!.uid);
      
      // Ensure user document exists
      await dbService.createUserIfNotExists(
        user!.displayName ?? 'Student',
        user!.email ?? '',
      );
      
      final doc = await dbService.getUserData();
      
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        debugPrint('ProfileScreen: User data loaded: $data');
        
        setState(() {
          _nameController.text = data['name'] ?? user!.displayName ?? '';
          _schoolController.text = data['school'] ?? '';
          _departmentController.text = data['department'] ?? '';
          _interestsController.text = data['interests'] ?? '';
          _bioController.text = data['bio'] ?? '';
          _skillsController.text = data['skills'] ?? '';
          _lookingForController.text = data['lookingFor'] ?? '';
          profileImageUrl = data['profileImageUrl'];
          _profileImageVersion = DateTime.now().millisecondsSinceEpoch;
          
          String? storedYear = data['year'];
          if (storedYear != null && _yearOptions.contains(storedYear)) {
            year = storedYear;
          } else {
            year = 'Junior';
          }
          
          _isLoading = false;
        });
      } else {
        debugPrint('ProfileScreen: User document does not exist');
        setState(() {
          _nameController.text = user!.displayName ?? '';
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('ProfileScreen: Error loading user data: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading profile: ${e.toString()}'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _imageBytes = bytes;
        });
      }
    } catch (e) {
      debugPrint('ProfileScreen: Error picking image: $e');
    }
  }

  Future<String?> _uploadImage() async {
    if (_imageBytes == null) {
      debugPrint('ProfileScreen: No new image to upload, returning current URL');
      return profileImageUrl;
    }
    
    try {
      debugPrint('ProfileScreen: Starting image upload...');
      final now = DateTime.now().millisecondsSinceEpoch;
      final ref = FirebaseStorage.instance
          .ref()
          .child('user_profiles')
          .child(user!.uid)
          .child('profile_$now.jpg');
      
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {'userId': user!.uid},
      );

      // Add a timeout to the upload task
      final uploadTask = ref.putData(_imageBytes!, metadata);
      final TaskSnapshot snapshot = await uploadTask.timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          debugPrint('ProfileScreen: Upload timed out after 30 seconds');
          throw Exception('Image upload timed out. Please check your connection.');
        },
      );
      
      debugPrint('ProfileScreen: Image uploaded, state: ${snapshot.state}');
      
      final downloadUrl = await snapshot.ref.getDownloadURL();
      debugPrint('ProfileScreen: Got download URL: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      debugPrint('ProfileScreen: Error uploading image: $e');
      rethrow;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete the required fields first.')),
      );
      return;
    }

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Not logged in')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      String? imageUrl = profileImageUrl;
      bool imageUploadFailed = false;

      // Save text/profile changes even if image upload fails.
      if (_imageBytes != null) {
        try {
          imageUrl = await _uploadImage();
        } catch (e) {
          imageUploadFailed = true;
          debugPrint('ProfileScreen: Image upload failed, continuing save: $e');
        }
      }

      await DatabaseService(uid: user!.uid).updateUserProfile(
        name: _nameController.text.trim(),
        school: _schoolController.text.trim(),
        department: _departmentController.text.trim(),
        email: user!.email,
        profileImageUrl: imageUrl,
        year: year,
        interests: _interestsController.text.trim(),
        bio: _bioController.text.trim(),
        skills: _skillsController.text.trim(),
        lookingFor: _lookingForController.text.trim(),
      );

      if (!mounted) return;
      setState(() {
        _isSaving = false;
        profileImageUrl = imageUrl;
        _imageBytes = null;
        _profileImageVersion = DateTime.now().millisecondsSinceEpoch;
      });

      await _showProfileSavedDialog(imageUploadFailed: imageUploadFailed);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving profile: ${e.toString().replaceAll('Exception: ', '')}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showProfileSavedDialog({required bool imageUploadFailed}) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.green),
            SizedBox(width: 10),
            Text('Profile Saved'),
          ],
        ),
        content: Text(
          imageUploadFailed
              ? 'Your profile details were saved, but image upload failed. Please try the image again.'
              : 'Your profile changes were saved successfully.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // Background Gradients
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    colorScheme.primary.withValues(alpha: 0.1),
                    colorScheme.primary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: CustomScrollView(
              slivers: [
                // Custom App Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'My Profile',
                          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1),
                        ),
                        Row(
                          children: [
                            if (_isSaving)
                              const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            else
                              IconButton(
                                icon: Icon(Icons.done_all_rounded, color: colorScheme.primary),
                                onPressed: _saveProfile,
                                tooltip: 'Save Changes',
                              ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.settings_outlined, size: 22),
                              onPressed: _openProfileSettings,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Profile Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: colorScheme.primary.withValues(alpha: 0.2), width: 4),
                                image: _imageBytes != null
                                  ? DecorationImage(image: MemoryImage(_imageBytes!), fit: BoxFit.cover)
                                  : (profileImageUrl != null && profileImageUrl!.isNotEmpty
                                    ? DecorationImage(image: NetworkImage(_buildVersionedImageUrl(profileImageUrl!)), fit: BoxFit.cover)
                                    : null),
                                color: isDark ? AppTheme.slate900 : AppTheme.slate100,
                              ),
                              child: _imageBytes == null && (profileImageUrl == null || profileImageUrl!.isEmpty)
                                ? Icon(Icons.person_rounded, size: 60, color: AppTheme.slate400.withValues(alpha: 0.5))
                                : null,
                            ),
                            GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: theme.scaffoldBackgroundColor, width: 3),
                                  boxShadow: [
                                    BoxShadow(
                                      color: colorScheme.primary.withValues(alpha: 0.4),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.add_a_photo_rounded, color: Colors.white, size: 16),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _nameController.text.isEmpty ? 'Student Name' : _nameController.text,
                          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${year ?? "Junior"} · ${_departmentController.text.isEmpty ? "Student" : _departmentController.text}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Form Sections
                SliverPadding(
                  padding: const EdgeInsets.all(24),
                  sliver: SliverToBoxAdapter(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle(textTheme, 'Academic Information'),
                          const SizedBox(height: 20),
                          _buildModernField(
                            label: 'Full Name',
                            controller: _nameController,
                            icon: Icons.person_outline_rounded,
                            validator: (val) => val!.isEmpty ? 'Name is required' : null,
                          ),
                          const SizedBox(height: 16),
                          _buildModernField(
                            label: 'University / School',
                            controller: _schoolController,
                            icon: Icons.school_outlined,
                            validator: (val) => val!.isEmpty ? 'School is required' : null,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: _buildModernField(
                                  label: 'Department',
                                  controller: _departmentController,
                                  icon: Icons.account_tree_outlined,
                                  validator: (val) => val!.isEmpty ? 'Dept is required' : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildModernDropdown(
                                  label: 'Year',
                                  value: year ?? 'Junior',
                                  items: _yearOptions,
                                  onChanged: (val) => setState(() => year = val),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildModernField(
                            label: 'Bio',
                            controller: _bioController,
                            icon: Icons.person_search_outlined,
                            maxLines: 3,
                          ),
                          const SizedBox(height: 16),
                          _buildModernField(
                            label: 'Skills (e.g., Coding, Design)',
                            controller: _skillsController,
                            icon: Icons.build_circle_outlined,
                            maxLines: 2,
                          ),
                          const SizedBox(height: 16),
                          _buildModernField(
                            label: 'Interests',
                            controller: _interestsController,
                            icon: Icons.lightbulb_outline_rounded,
                            maxLines: 2,
                          ),
                          const SizedBox(height: 16),
                          _buildModernField(
                            label: 'Looking For (e.g., Study Partner)',
                            controller: _lookingForController,
                            icon: Icons.search_rounded,
                            maxLines: 2,
                          ),
                          
                          const SizedBox(height: 32),
                          _buildSectionTitle(textTheme, 'Preferences'),
                          const SizedBox(height: 16),
                          _buildSettingToggle(
                            textTheme,
                            icon: Icons.notifications_none_rounded,
                            title: 'Push Notifications',
                            subtitle: 'Important deadlines & updates',
                            value: _notificationsEnabled,
                            onChanged: (value) => setState(() => _notificationsEnabled = value),
                          ),
                          _buildSettingToggle(
                            textTheme,
                            icon: Icons.visibility_outlined,
                            title: 'Profile Visibility',
                            subtitle: 'Allow peers to find you',
                            value: _profileVisible,
                            onChanged: (value) => setState(() => _profileVisible = value),
                          ),
                          _buildSettingToggle(
                            textTheme,
                            icon: Icons.dark_mode_outlined,
                            title: 'Dark Mode',
                            subtitle: 'Switch between dark and white mode',
                            value: widget.currentThemeMode == ThemeMode.dark,
                            onChanged: (value) => widget.onThemeModeChanged(
                              value ? ThemeMode.dark : ThemeMode.light,
                            ),
                          ),
                          _buildActionTile(
                            textTheme: textTheme,
                            icon: Icons.privacy_tip_outlined,
                            title: 'Privacy Policy',
                            subtitle: 'Read how your data is used',
                            onTap: () => Navigator.pushNamed(context, '/privacy'),
                          ),
                          _buildActionTile(
                            textTheme: textTheme,
                            icon: Icons.gavel_outlined,
                            title: 'Terms of Service',
                            subtitle: 'Read app rules and guidelines',
                            onTap: () => Navigator.pushNamed(context, '/terms'),
                          ),
                          
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: TextButton.icon(
                              onPressed: () async {
                                await FirebaseAuth.instance.signOut();
                                if (!context.mounted) return;
                                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.error,
                                backgroundColor: AppTheme.error.withValues(alpha: 0.05),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              icon: const Icon(Icons.logout_rounded),
                              label: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(height: 100), // Space for bottom nav
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Custom Bottom Navigation Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              margin: const EdgeInsets.all(24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    height: 80,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: (isDark ? AppTheme.slate950 : Colors.white).withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: (isDark ? AppTheme.slate800 : AppTheme.slate200).withValues(alpha: 0.5),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        _buildNavItem(context, Icons.home_rounded, 'Home', false, () => Navigator.pushNamed(context, '/dashboard')),
                        _buildNavItem(context, Icons.search_rounded, 'Search', false, () => Navigator.pushNamed(context, '/search')),
                        _buildNavItem(context, Icons.calendar_today_rounded, 'Schedule', false, () => Navigator.pushNamed(context, '/schedule')),
                        _buildNavItem(context, Icons.person_rounded, 'Profile', true, () {}),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(TextTheme textTheme, String title) {
    return Text(
      title,
      style: textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w900,
        color: AppTheme.slate500,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildModernField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        filled: true,
        fillColor: isDark ? AppTheme.slate900.withValues(alpha: 0.5) : AppTheme.slate50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)),
        ),
      ),
    );
  }

  Widget _buildModernDropdown({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DropdownButtonFormField<String>(
      initialValue: value,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white : AppTheme.slate900,
      ),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: isDark ? AppTheme.slate900.withValues(alpha: 0.5) : AppTheme.slate50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildSettingToggle(TextTheme textTheme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: colorScheme.primary, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                Text(subtitle, style: textTheme.bodySmall?.copyWith(color: AppTheme.slate400)),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: colorScheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required TextTheme textTheme,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colorScheme.primary, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                    Text(subtitle, style: textTheme.bodySmall?.copyWith(color: AppTheme.slate400)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }

  void _openProfileSettings() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(this.context, '/privacy');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.gavel_outlined),
                  title: const Text('Terms of Service'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(this.context, '/terms');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, String label, bool isActive, VoidCallback onTap) {
    final colorScheme = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? colorScheme.primary : AppTheme.slate400,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w900 : FontWeight.w500,
                color: isActive ? colorScheme.primary : AppTheme.slate400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _buildVersionedImageUrl(String url) {
    final separator = url.contains('?') ? '&' : '?';
    return '$url${separator}v=$_profileImageVersion';
  }
}

