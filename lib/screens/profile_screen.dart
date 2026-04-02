import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:campusconnect/theme.dart';
import 'package:campusconnect/services/database_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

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
  
  String? profileImageUrl;
  String? year;
  
  bool _isLoading = true;
  bool _isSaving = false;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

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
          profileImageUrl = data['profileImageUrl'];
          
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
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint('ProfileScreen: Error picking image: $e');
    }
  }

  Future<String?> _uploadImage() async {
    if (_imageFile == null) return profileImageUrl;
    
    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('user_profiles')
          .child('${user!.uid}.jpg');
      
      await ref.putFile(_imageFile!);
      return await ref.getDownloadURL();
    } catch (e) {
      return profileImageUrl;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Not logged in')),
      );
      return;
    }
    
    setState(() => _isSaving = true);
    
    try {
      String? imageUrl = await _uploadImage();
      
      // Use DatabaseService for consistent data handling
      await DatabaseService(uid: user!.uid).updateUserProfile(
        name: _nameController.text.trim(),
        school: _schoolController.text.trim(),
        department: _departmentController.text.trim(),
        email: user!.email,
        profileImageUrl: imageUrl,
        year: year,
        interests: _interestsController.text.trim(),
      );
      
      setState(() {
        _isSaving = false;
        profileImageUrl = imageUrl;
        _imageFile = null;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Profile save error: $e');
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving profile: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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
                              onPressed: () {},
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
                                image: _imageFile != null
                                  ? DecorationImage(image: FileImage(_imageFile!), fit: BoxFit.cover)
                                  : (profileImageUrl != null && profileImageUrl!.isNotEmpty
                                    ? DecorationImage(image: NetworkImage(profileImageUrl!), fit: BoxFit.cover)
                                    : null),
                                color: isDark ? AppTheme.slate900 : AppTheme.slate100,
                              ),
                              child: _imageFile == null && (profileImageUrl == null || profileImageUrl!.isEmpty)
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
                            label: 'Interests & Skills',
                            controller: _interestsController,
                            icon: Icons.lightbulb_outline_rounded,
                            maxLines: 3,
                          ),
                          
                          const SizedBox(height: 32),
                          _buildSectionTitle(textTheme, 'Preferences'),
                          const SizedBox(height: 16),
                          _buildSettingToggle(
                            textTheme,
                            icon: Icons.notifications_none_rounded,
                            title: 'Push Notifications',
                            subtitle: 'Important deadlines & updates',
                            value: true,
                          ),
                          _buildSettingToggle(
                            textTheme,
                            icon: Icons.visibility_outlined,
                            title: 'Profile Visibility',
                            subtitle: 'Allow peers to find you',
                            value: true,
                          ),
                          
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: TextButton.icon(
                              onPressed: () async {
                                await FirebaseAuth.instance.signOut();
                                if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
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
                        _buildNavItem(context, Icons.search_rounded, 'Search', false, () {}),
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
      value: value,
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
            onChanged: (v) {},
            activeColor: colorScheme.primary,
          ),
        ],
      ),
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
}

