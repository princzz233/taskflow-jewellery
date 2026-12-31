import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../constants/app_theme.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppConstants.animationSlow,
      vsync: this,
    );
    _slideAnimation = Tween<double>(begin: 50, end: 0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();

    // Pre-fill for demo
    _emailController.text = 'manager@jewellery.com';
    _passwordController.text = 'password123';
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    // For demo, find user by email
    final users = ref.read(storageServiceProvider).getAllUsers();
    final user = users.firstWhere(
      (u) => u.email == _emailController.text.trim(),
      orElse: () => _createDemoUser(),
    );

    await ref.read(currentUserProvider.notifier).setCurrentUser(user);

    if (mounted) {
      context.go('/dashboard');
    }
  }

  User _createDemoUser() {
    return User(
      id: 'demo_manager',
      name: 'Rajesh Kumar',
      email: _emailController.text.trim(),
      phone: '+91 98765 43210',
      role: UserRole.manager,
      avatarUrl: '',
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
      isActive: true,
      department: 'Sales',
      position: 'Sales Manager',
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width >= AppConstants.breakpointDesktop;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppConstants.primaryGradient,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(
                isDesktop ? AppConstants.spacingXXL : AppConstants.spacingLG,
              ),
              child: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _slideAnimation.value),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isDesktop ? 440 : double.infinity,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Logo & Branding
                            _buildHeader(),
                            const SizedBox(height: AppConstants.spacingXXL),

                            // Login Card
                            _buildLoginCard(),

                            const SizedBox(height: AppConstants.spacingLG),

                            // Footer
                            _buildFooter(),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(AppConstants.radiusXL),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.diamond_outlined,
            size: 50,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: AppConstants.spacingLG),
        const Text(
          AppConstants.appName,
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: AppConstants.spacingXS),
        Text(
          AppConstants.appTagline,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Colors.white.withOpacity(0.9),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Welcome Back',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppConstants.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.spacingXS),
            Text(
              'Sign in to manage your team tasks',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppConstants.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.spacingXL),

            // Email Field
            CustomTextField(
              controller: _emailController,
              label: 'Email Address',
              hint: 'manager@company.com',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: AppConstants.spacingMD),

            // Password Field
            CustomTextField(
              controller: _passwordController,
              label: 'Password',
              hint: 'Enter your password',
              prefixIcon: Icons.lock_outlined,
              obscureText: _obscurePassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: AppConstants.textSecondary,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: AppConstants.spacingSM),

            // Forgot Password
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  // TODO: Implement forgot password
                },
                child: const Text('Forgot Password?'),
              ),
            ),
            const SizedBox(height: AppConstants.spacingLG),

            // Login Button
            PrimaryButton(
              text: 'Sign In',
              isLoading: _isLoading,
              onPressed: _handleLogin,
            ),
            const SizedBox(height: AppConstants.spacingLG),

            // Demo Accounts
            _buildDemoAccounts(),
          ],
        ),
      ),
    );
  }

  Widget _buildDemoAccounts() {
    return Column(
      children: [
        Divider(
          color: AppConstants.textSecondary.withOpacity(0.2),
        ),
        const SizedBox(height: AppConstants.spacingMD),
        Text(
          'Demo Accounts',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppConstants.textSecondary,
          ),
        ),
        const SizedBox(height: AppConstants.spacingMD),
        Wrap(
          spacing: AppConstants.spacingSM,
          runSpacing: AppConstants.spacingSM,
          alignment: WrapAlignment.center,
          children: [
            _buildDemoAccountButton('Manager', 'manager@jewellery.com'),
            _buildDemoAccountButton('Staff 1', 'staff1@jewellery.com'),
            _buildDemoAccountButton('Staff 2', 'staff2@jewellery.com'),
          ],
        ),
      ],
    );
  }

  Widget _buildDemoAccountButton(String label, String email) {
    return OutlinedButton(
      onPressed: () {
        _emailController.text = email;
        _passwordController.text = 'password123';
      },
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMD,
          vertical: AppConstants.spacingSM,
        ),
      ),
      child: Text(label),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          'Version ${AppConstants.version} (${AppConstants.buildNumber})',
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: AppConstants.spacingXS),
        Text(
          'Made by ${AppConstants.developerName}',
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.6),
          ),
        ),
      ],
    );
  }
}