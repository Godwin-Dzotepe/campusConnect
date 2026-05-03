import 'package:flutter/material.dart';
import 'package:campusconnect/theme.dart';
import 'package:campusconnect/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AuthService _auth = AuthService();
  final _formKey = GlobalKey<FormState>();
  
  String email = '';
  String password = '';
  String name = '';
  String school = '';
  String department = '';
  String error = '';
  bool loading = false;
  bool _isObscure = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {
          error = '';
        });
      }
    });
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
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Navigation & Brand
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                            onPressed: () => Navigator.pop(context),
                          ),
                          Row(
                            children: [
                              Icon(Icons.school, color: colorScheme.primary, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'CampusConnect',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 48), // Balance for back button
                        ],
                      ),
                    ),

                    // Header Section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            _tabController.index == 0 ? 'Welcome Back' : 'Create Account',
                            style: textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your gateway to the academic community',
                            style: textTheme.bodyMedium?.copyWith(
                              color: isDark ? AppTheme.slate400 : AppTheme.slate600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Tabs
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.slate900 : AppTheme.slate100,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: colorScheme.primary,
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        labelColor: Colors.white,
                        unselectedLabelColor: isDark ? AppTheme.slate400 : AppTheme.slate600,
                        labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        padding: const EdgeInsets.all(4),
                        onTap: (index) {
                          setState(() {}); // Force update for heading text
                        },
                        tabs: const [
                          Tab(text: 'Log In'),
                          Tab(text: 'Sign Up'),
                        ],
                      ),
                    ),
                    
                    // Form Area
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_tabController.index == 1) ...[
                              _buildLabel(textTheme, 'Full Name'),
                              const SizedBox(height: 8),
                              TextFormField(
                                validator: (val) => val!.isEmpty ? 'Enter your name' : null,
                                onChanged: (val) => setState(() => name = val),
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.person_outline),
                                  hintText: 'John Doe',
                                ),
                              ),
                              const SizedBox(height: 20),

                              _buildLabel(textTheme, 'University'),
                              const SizedBox(height: 8),
                              TextFormField(
                                validator: (val) => val!.isEmpty ? 'Enter your school' : null,
                                onChanged: (val) => setState(() => school = val),
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.apartment),
                                  hintText: 'University of Technology',
                                ),
                              ),
                              const SizedBox(height: 20),

                              _buildLabel(textTheme, 'Department'),
                              const SizedBox(height: 8),
                              TextFormField(
                                validator: (val) => val!.isEmpty ? 'Enter your department' : null,
                                onChanged: (val) => setState(() => department = val),
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.science_outlined),
                                  hintText: 'Computer Science',
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],

                            _buildLabel(textTheme, 'Email Address'),
                            const SizedBox(height: 8),
                            TextFormField(
                              validator: (val) {
                                final value = (val ?? '').trim();
                                if (value.isEmpty) return 'Enter an email';
                                final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                                if (!emailRegex.hasMatch(value)) {
                                  return 'Enter a valid email address';
                                }
                                return null;
                              },
                              onChanged: (val) => setState(() => email = val),
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.alternate_email),
                                hintText: 'name@example.com',
                              ),
                            ),
                            const SizedBox(height: 20),

                            _buildLabel(textTheme, 'Password'),
                            const SizedBox(height: 8),
                            TextFormField(
                              obscureText: _isObscure,
                              validator: (val) => val!.length < 6 ? 'Enter a password 6+ chars long' : null,
                              onChanged: (val) => setState(() => password = val),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.lock_outline),
                                hintText: '••••••••',
                                suffixIcon: IconButton(
                                  icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility),
                                  onPressed: () => setState(() => _isObscure = !_isObscure),
                                ),
                              ),
                            ),
                            
                            if (_tabController.index == 0)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _showForgotPasswordDialog,
                                  child: const Text('Forgot password?'),
                                ),
                              ),

                            if (error.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: colorScheme.error.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: colorScheme.error.withValues(alpha: 0.2)),
                                  ),
                                  child: Text(
                                    error,
                                    style: TextStyle(color: colorScheme.error, fontSize: 13, fontWeight: FontWeight.w600),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),

                            const SizedBox(height: 12),
                            SizedBox(
                              height: 56,
                              child: ElevatedButton(
                                onPressed: loading ? null : _handleAuth,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colorScheme.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 4,
                                  shadowColor: colorScheme.primary.withValues(alpha: 0.3),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                child: loading 
                                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(_tabController.index == 0 ? 'Sign In' : 'Create Account'),
                                        const SizedBox(width: 8),
                                        const Icon(Icons.arrow_forward, size: 18),
                                      ],
                                    ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            Row(
                              children: [
                                const Expanded(child: Divider()),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text('OR CONTINUE WITH', style: textTheme.labelSmall?.copyWith(color: AppTheme.slate400)),
                                ),
                                const Expanded(child: Divider()),
                              ],
                            ),
                            const SizedBox(height: 24),

                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 52,
                                    child: OutlinedButton.icon(
                                      onPressed: _handleGoogleSignIn,
                                      style: OutlinedButton.styleFrom(
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      icon: const Icon(Icons.g_mobiledata, size: 28),
                                      label: const Text('Google'),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: SizedBox(
                                    height: 52,
                                    child: OutlinedButton.icon(
                                      onPressed: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('EduID login is coming soon. Use Email or Google for now.'),
                                          ),
                                        );
                                      },
                                      style: OutlinedButton.styleFrom(
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      icon: const Icon(Icons.school_outlined, size: 20),
                                      label: const Text('EduID'),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Registration CTA (Matching Snippet)
            if (_tabController.index == 0)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.05),
                  border: Border(
                    top: BorderSide(color: colorScheme.primary.withValues(alpha: 0.1)),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'New to your campus digital hub',
                      style: textTheme.bodySmall?.copyWith(
                        color: isDark ? AppTheme.slate400 : AppTheme.slate600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => _tabController.animateTo(1),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.3), width: 2),
                          foregroundColor: colorScheme.primary,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            fontSize: 12,
                          ),
                        ),
                        child: const Text('CREATE STUDENT ACCOUNT'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: textTheme.bodySmall?.copyWith(color: AppTheme.slate400, fontSize: 10),
                        children: [
                          const TextSpan(text: 'By joining, you agree to our '),
                          TextSpan(
                            text: 'Academic Integrity Policy',
                            style: TextStyle(color: colorScheme.primary, decoration: TextDecoration.underline),
                          ),
                          const TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Terms of Service',
                            style: TextStyle(color: colorScheme.primary, decoration: TextDecoration.underline),
                          ),
                          const TextSpan(text: '.'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(TextTheme textTheme, String label) {
    return Text(
      label,
      style: textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: AppTheme.slate500,
      ),
    );
  }

  Future<void> _handleAuth() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        loading = true;
        error = '';
      });
      try {
        final result = _tabController.index == 0
            ? await _auth.signInWithEmailAndPassword(email, password)
            : await _auth.registerWithEmailAndPassword(email, password, name, school, department);

        if (!mounted) return;
        if (result != null) {
          Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
          return;
        }
        setState(() {
          error = 'Authentication failed. Please try again.';
          loading = false;
        });
      } catch (e) {
        if (!mounted) return;
        setState(() {
          error = e.toString().replaceFirst('Exception: ', '');
          loading = false;
        });
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      loading = true;
      error = '';
    });
    try {
      final result = await _auth.signInWithGoogle();
      if (result == null) {
        if (!mounted) return;
        setState(() {
          error = 'Google Sign In failed. Please try again.';
          loading = false;
        });
        return;
      }
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
        loading = false;
      });
    }
  }

  void _showForgotPasswordDialog() {
    final resetEmailController = TextEditingController(text: email.trim());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter your email to receive a reset link.'),
            const SizedBox(height: 16),
            TextFormField(
              controller: resetEmailController,
              decoration: const InputDecoration(
                hintText: 'name@example.com',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final resetEmail = resetEmailController.text.trim();
              if (resetEmail.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter your email first.')),
                );
                return;
              }
              try {
                await _auth.sendPasswordResetEmail(resetEmail);
                if (!context.mounted) return;
                Navigator.pop(context);
                if (!mounted) return;
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(content: Text('Password reset link sent. Check your inbox.')),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
                );
              }
            },
            child: const Text('Send Reset Link'),
          ),
        ],
      ),
    );
  }
}

