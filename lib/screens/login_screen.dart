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
      setState(() {
        error = '';
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          'CampusConnect',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48), // Balance for back button
                  ],
                ),
              ),

              // Hero Image
              Container(
                height: 180,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppTheme.primary.withOpacity(0.1),
                  image: const DecorationImage(
                    image: NetworkImage(
                      'https://lh3.googleusercontent.com/aida-public/AB6AXuBslj5w3sPaKG8iv0V-tYVMkF8rRmYqkQS1PptfYWMlslX6VEztMvGIgjmPsCUhVKT_a0-AdUS1IR31hZgToeAnSwSO6YseZEUb6xwNzHhQLCBDMI1wh7cp-0s6N0dv1VapY8Ujgp6TPmgowJs1Bb9K4V-cRPV6WCioBWvHmmJKPq2QtMq9eBD1nOMB6y8eAzejy3rKqUsBxL0Ykbvt47piyp-erGgLfylXz_pLn9WilVGMCSnXQJM3tWAEVuZsyoZj5xz0-lZntfk',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Welcome Text
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Text(
                      _tabController.index == 0 ? 'Welcome Back' : 'Create Account',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your gateway to the academic community',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Tabs
              TabBar(
                controller: _tabController,
                indicatorColor: AppTheme.primary,
                labelColor: AppTheme.primary,
                unselectedLabelColor: Colors.grey,
                indicatorWeight: 3,
                tabs: const [
                  Tab(text: 'Login'),
                  Tab(text: 'Sign Up'),
                ],
              ),
              
              // Login Form Area
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_tabController.index == 1) ...[
                        // User Name
                        const Text('User Name', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        TextFormField(
                          validator: (val) => val!.isEmpty ? 'Enter your name' : null,
                          onChanged: (val) => setState(() => name = val),
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.person_outline),
                            hintText: 'John Doe',
                          ),
                        ),
                        const SizedBox(height: 16),

                        // School Name
                        const Text('School Name', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        TextFormField(
                          validator: (val) => val!.isEmpty ? 'Enter your school' : null,
                          onChanged: (val) => setState(() => school = val),
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.apartment),
                            hintText: 'University of Technology',
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Department Name
                        const Text('Department Name', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        TextFormField(
                          validator: (val) => val!.isEmpty ? 'Enter your department' : null,
                          onChanged: (val) => setState(() => department = val),
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.science_outlined),
                            hintText: 'Computer Science',
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Email
                      const Text('Gmail Address', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextFormField(
                        validator: (val) => val!.isEmpty ? 'Enter an email' : null,
                        onChanged: (val) {
                          setState(() => email = val);
                        },
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.email_outlined),
                          hintText: 'student@gmail.com',
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Password
                      const Text('Password', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextFormField(
                        obscureText: _isObscure,
                        validator: (val) => val!.length < 6 ? 'Enter a password 6+ chars long' : null,
                        onChanged: (val) {
                          setState(() => password = val);
                        },
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.lock_outline),
                          hintText: '••••••••',
                          suffixIcon: IconButton(
                            icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility),
                            onPressed: () {
                              setState(() {
                                _isObscure = !_isObscure;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      if (error.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            error,
                            style: const TextStyle(color: Colors.red, fontSize: 14.0),
                          ),
                        ),

                      // Remember Me & Forgot Password
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Checkbox(value: false, onChanged: (v) {}),
                              const Text('Remember me'),
                            ],
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text('Forgot password?'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Sign In Button
                      ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            setState(() => loading = true);
                            dynamic result;
                            if (_tabController.index == 0) {
                              result = await _auth.signInWithEmailAndPassword(email, password);
                            } else {
                              result = await _auth.registerWithEmailAndPassword(email, password, name, school, department);
                            }
                            if (result == null) {
                              setState(() {
                                error = 'Could not process request with those credentials';
                                loading = false;
                              });
                            } else {
                              Navigator.pushNamed(context, '/dashboard');
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: AppTheme.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              loading ? 'Processing...' : (_tabController.index == 0 ? 'Sign In' : 'Sign Up'),
                              style: const TextStyle(fontSize: 16, color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            if (!loading) const Icon(Icons.login, color: Colors.white),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Divider
                      const Row(
                        children: [
                          Expanded(child: Divider()),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text('OR CONNECT WITH', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ),
                          Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Social Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                setState(() => loading = true);
                                dynamic result = await _auth.signInWithGoogle();
                                if (result == null) {
                                  setState(() {
                                    error = 'Google Sign In failed';
                                    loading = false;
                                  });
                                } else {
                                  Navigator.pushNamed(context, '/dashboard');
                                }
                              },
                              icon: const Icon(Icons.g_mobiledata, size: 32, color: AppTheme.slate900),
                              label: const Text('Google', style: TextStyle(color: AppTheme.slate900)),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                side: BorderSide(color: Colors.grey[300]!),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.account_balance, color: AppTheme.primary),
                              label: const Text('EduID', style: TextStyle(color: AppTheme.slate900)),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                side: BorderSide(color: Colors.grey[300]!),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom CTA
              Container(
                color: AppTheme.primary.withOpacity(0.05),
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text('New to your campus digital hub?'),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {
                        _tabController.animateTo(1);
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppTheme.primary.withOpacity(0.5)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text('CREATE STUDENT ACCOUNT'),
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
}
