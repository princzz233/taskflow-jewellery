import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import '../widgets/primary_button.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _departmentController = TextEditingController();
  final _positionController = TextEditingController();
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final user = ref.read(currentUserProvider);
    if (user != null) {
      _nameController.text = user.name;
      _emailController.text = user.email;
      _phoneController.text = user.phone;
      _departmentController.text = user.department ?? '';
      _positionController.text = user.position ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _departmentController.dispose();
    _positionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final tasksAsync = ref.watch(allTasksProvider);
    final notificationsAsync = ref.watch(userNotificationsProvider(currentUser?.id ?? ''));

    if (currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (!_isEditing)
            IconButtonWidget(
              icon: Icons.edit_outlined,
              onPressed: () => setState(() => _isEditing = true),
              tooltip: 'Edit Profile',
            )
          else
            TextButton(
              onPressed: _isLoading ? null : _cancelEdit,
              child: const Text('Cancel'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingMD),
        child: Column(
          children: [
            // Profile Header
            _buildProfileHeader(currentUser),
            const SizedBox(height: AppConstants.spacingXL),

            // Profile Form
            Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(
                    controller: _nameController,
                    label: 'Full Name *',
                    hint: 'Enter your name',
                    prefixIcon: Icons.person_outlined,
                    enabled: _isEditing,
                    validator: (v) => v?.trim().isEmpty == true ? 'Name is required' : null,
                  ),
                  const SizedBox(height: AppConstants.spacingMD),

                  CustomTextField(
                    controller: _emailController,
                    label: 'Email *',
                    hint: 'email@company.com',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    enabled: _isEditing,
                    validator: (v) {
                      if (v?.trim().isEmpty == true) return 'Email is required';
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v!)) return 'Invalid email';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppConstants.spacingMD),

                  CustomTextField(
                    controller: _phoneController,
                    label: 'Phone',
                    hint: '+91 XXXXX XXXXX',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    enabled: _isEditing,
                  ),
                  const SizedBox(height: AppConstants.spacingMD),

                  if (currentUser.role == UserRole.staff) ...[
                    CustomTextField(
                      controller: _departmentController,
                      label: 'Department',
                      hint: 'e.g., Sales, Design, Production',
                      prefixIcon: Icons.business_outlined,
                      enabled: _isEditing,
                    ),
                    const SizedBox(height: AppConstants.spacingMD),

                    CustomTextField(
                      controller: _positionController,
                      label: 'Position',
                      hint: 'e.g., Sales Executive, Designer',
                      prefixIcon: Icons.work_outline,
                      enabled: _isEditing,
                    ),
                    const SizedBox(height: AppConstants.spacingMD),
                  ],

                  if (_isEditing) ...[
                    const SizedBox(height: AppConstants.spacingLG),
                    Row(
                      children: [
                        Expanded(
                          child: SecondaryButton(
                            text: 'Cancel',
                            onPressed: _cancelEdit,
                          ),
                        ),
                        const SizedBox(width: AppConstants.spacingMD),
                        Expanded(
                          child: PrimaryButton(
                            text: 'Save Changes',
                            isLoading: _isLoading,
                            onPressed: _saveProfile,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingXXL),

            // Stats Section
            _buildStatsSection(tasksAsync, notificationsAsync, currentUser),
            const SizedBox(height: AppConstants.spacingXXL),

            // Role Badge
            _buildRoleBadge(currentUser),
            const SizedBox(height: AppConstants.spacingXXL),

            // App Info
            _buildAppInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(User user) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: AppConstants.primaryColor.withOpacity(0.1),
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.primaryColor,
                ),
              ),
            ),
            if (_isEditing)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor,
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                ),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
              ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingLG),
        Text(
          user.name,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppConstants.spacingXS),
        Text(
          user.email,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppConstants.textSecondary,
          ),
        ),
        if (user.position != null) ...[
          const SizedBox(height: AppConstants.spacingSM),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingMD,
              vertical: AppConstants.spacingXS,
            ),
            decoration: BoxDecoration(
              color: AppConstants.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
            ),
            child: Text(
              user.position!,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppConstants.primaryColor,
              ),
            ),
          ),
        ],
        if (user.department != null) ...[
          const SizedBox(height: AppConstants.spacingSM),
          Text(
            user.department!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppConstants.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatsSection(
    AsyncValue<List<Task>> tasksAsync,
    AsyncValue<List<Notification>> notificationsAsync,
    User user,
  ) {
    return tasksAsync.when(
      data: (tasks) {
        final userTasks = tasks.where((t) => t.assignedToId == user.id).toList();
        final pendingCount = userTasks.where((t) => t.status == TaskStatus.pending || t.status == TaskStatus.inProgress).length;
        final completedCount = userTasks.where((t) => t.status == TaskStatus.completed).length;
        final overdueCount = userTasks.where((t) => t.isOverdue).length;

        return notificationsAsync.when(
          data: (notifications) {
            final unreadCount = notifications.where((n) => !n.isRead).length;

            return Container(
              padding: const EdgeInsets.all(AppConstants.spacingLG),
              decoration: BoxDecoration(
                color: AppConstants.surfaceColor,
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Statistics',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingLG),
                  Row(
                    children: [
                      Expanded(child: _buildStatItem('Active Tasks', pendingCount.toString(), Icons.play_circle, AppConstants.primaryColor)),
                      Expanded(child: _buildStatItem('Completed', completedCount.toString(), Icons.check_circle, AppConstants.successColor)),
                      Expanded(child: _buildStatItem('Overdue', overdueCount.toString(), Icons.warning_amber, AppConstants.errorColor)),
                      Expanded(child: _buildStatItem('Unread', unreadCount.toString(), Icons.notifications, AppConstants.accentColor)),
                    ],
                  ),
                ],
              ),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppConstants.spacingSM),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppConstants.radiusSM),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: AppConstants.spacingSM),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppConstants.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildRoleBadge(User user) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      decoration: BoxDecoration(
        color: user.role.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        border: Border.all(color: user.role.color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.badge_outlined, color: user.role.color, size: 24),
          const SizedBox(width: AppConstants.spacingSM),
          Text(
            'Logged in as ${user.role.displayName}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: user.role.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppInfo() {
    return Column(
      children: [
        Divider(color: AppConstants.textSecondary.withOpacity(0.2)),
        const SizedBox(height: AppConstants.spacingMD),
        Text(
          '${AppConstants.appName} v${AppConstants.version}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppConstants.textSecondary,
          ),
        ),
        const SizedBox(height: AppConstants.spacingXS),
        Text(
          'Made by ${AppConstants.developerName}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppConstants.textSecondary,
          ),
        ),
        const SizedBox(height: AppConstants.spacingXS),
        Text(
          'Professional Task Management for Jewellery Industry',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppConstants.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final storage = ref.read(storageServiceProvider);
      final currentUser = ref.read(currentUserProvider);
      if (currentUser == null) return;

      final updatedUser = currentUser.copyWith(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        department: _departmentController.text.trim().isEmpty ? null : _departmentController.text.trim(),
        position: _positionController.text.trim().isEmpty ? null : _positionController.text.trim(),
      );

      await storage.saveUser(updatedUser);
      await ref.read(currentUserProvider.notifier).setCurrentUser(updatedUser);
      ref.invalidate(allUsersProvider);

      if (mounted) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully'), backgroundColor: AppConstants.successColor),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update profile: $e'), backgroundColor: AppConstants.errorColor),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _cancelEdit() {
    _loadUserData();
    setState(() => _isEditing = false);
  }
}