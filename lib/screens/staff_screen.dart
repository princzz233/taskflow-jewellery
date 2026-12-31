import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../models/user.dart';
import '../models/task.dart';
import '../providers/app_providers.dart';
import '../widgets/primary_button.dart';

class StaffScreen extends ConsumerStatefulWidget {
  const StaffScreen({super.key});

  @override
  ConsumerState<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends ConsumerState<StaffScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final staffAsync = ref.watch(staffUsersProvider);
    final tasksAsync = ref.watch(allTasksProvider);
    final isManager = currentUser?.role == UserRole.manager || currentUser?.role == UserRole.admin;

    if (!isManager) {
      return Scaffold(
        appBar: AppBar(title: const Text('Staff')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, size: 64, color: AppConstants.textSecondary),
              SizedBox(height: AppConstants.spacingMD),
              Text('Access Denied', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              SizedBox(height: AppConstants.spacingSM),
              Text('Only managers can view staff', style: TextStyle(color: AppConstants.textSecondary)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Members'),
        actions: [
          IconButtonWidget(
            icon: Icons.person_add_outlined,
            onPressed: _showAddStaffDialog,
            tooltip: 'Add Staff',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingMD),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search staff...',
                prefixIcon: const Icon(Icons.search, color: AppConstants.textSecondary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                ),
                filled: true,
                fillColor: AppConstants.backgroundColor,
              ),
              onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
            ),
          ),

          // Staff List
          Expanded(
            child: staffAsync.when(
              data: (staff) {
                final filteredStaff = staff.where((s) =>
                  s.name.toLowerCase().contains(_searchQuery) ||
                  s.email.toLowerCase().contains(_searchQuery) ||
                  (s.department?.toLowerCase().contains(_searchQuery) ?? false)
                ).toList();

                if (filteredStaff.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppConstants.spacingMD),
                  itemCount: filteredStaff.length,
                  itemBuilder: (context, index) {
                    final member = filteredStaff[index];
                    return _buildStaffCard(member, tasksAsync);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: AppConstants.errorColor),
                    const SizedBox(height: AppConstants.spacingMD),
                    Text('Failed to load staff', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppConstants.spacingSM),
                    Text(error.toString(), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppConstants.textSecondary)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddStaffDialog,
        icon: const Icon(Icons.person_add),
        label: const Text('Add Staff'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildStaffCard(User member, AsyncValue<List<Task>> tasksAsync) {
    return tasksAsync.when(
      data: (tasks) {
        final memberTasks = tasks.where((t) => t.assignedToId == member.id).toList();
        final pendingCount = memberTasks.where((t) => t.status == TaskStatus.pending || t.status == TaskStatus.inProgress).length;
        final completedCount = memberTasks.where((t) => t.status == TaskStatus.completed).length;
        final overdueCount = memberTasks.where((t) => t.isOverdue).length;

        return Card(
          margin: const EdgeInsets.only(bottom: AppConstants.spacingMD),
          child: InkWell(
            onTap: () => _showStaffDetail(member, memberTasks),
            borderRadius: BorderRadius.circular(AppConstants.radiusMD),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingMD),
              child: Row(
                children: [
                  // Avatar
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppConstants.primaryColor.withOpacity(0.1),
                    child: Text(
                      member.name.isNotEmpty ? member.name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingMD),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                member.name,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (member.position != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppConstants.spacingXS,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppConstants.primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                                ),
                                child: Text(
                                  member.position!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppConstants.primaryColor,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spacingXS),
                        Text(
                          member.email,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppConstants.textSecondary,
                          ),
                        ),
                        if (member.department != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            member.department!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppConstants.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Stats
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildMiniStat('Active', pendingCount, AppConstants.primaryColor),
                      const SizedBox(height: 4),
                      _buildMiniStat('Done', completedCount, AppConstants.successColor),
                      const SizedBox(height: 4),
                      if (overdueCount > 0)
                        _buildMiniStat('Overdue', overdueCount, AppConstants.errorColor),
                    ],
                  ),

                  const SizedBox(width: AppConstants.spacingSM),
                  Icon(Icons.chevron_right, color: AppConstants.textSecondary),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildMiniStat(String label, int count, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: $count',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingXXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppConstants.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusXL),
              ),
              child: Icon(Icons.people_outline, size: 50, color: AppConstants.primaryColor),
            ),
            const SizedBox(height: AppConstants.spacingLG),
            Text('No Staff Members', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppConstants.spacingSM),
            Text('Add team members to start assigning tasks', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppConstants.textSecondary), textAlign: TextAlign.center),
            const SizedBox(height: AppConstants.spacingLG),
            PrimaryButton(text: 'Add First Staff Member', onPressed: _showAddStaffDialog, width: 280),
          ],
        ),
      ),
    );
  }

  void _showAddStaffDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusLG)),
      ),
      builder: (context) => _AddStaffBottomSheet(),
    );
  }

  void _showStaffDetail(User member, List<Task> tasks) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusLG)),
      ),
      builder: (context) => _StaffDetailSheet(member: member, tasks: tasks),
    );
  }
}

class _AddStaffBottomSheet extends ConsumerStatefulWidget {
  @override
  ConsumerState<_AddStaffBottomSheet> createState() => _AddStaffBottomSheetState();
}

class _AddStaffBottomSheetState extends ConsumerState<_AddStaffBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _departmentController = TextEditingController();
  final _positionController = TextEditingController();
  bool _isLoading = false;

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
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: AppConstants.spacingLG,
        right: AppConstants.spacingLG,
        top: AppConstants.spacingLG,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Add Staff Member', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: AppConstants.spacingLG),

            CustomTextField(
              controller: _nameController,
              label: 'Full Name *',
              hint: 'Enter full name',
              prefixIcon: Icons.person_outlined,
              validator: (v) => v?.trim().isEmpty == true ? 'Name is required' : null,
            ),
            const SizedBox(height: AppConstants.spacingMD),

            CustomTextField(
              controller: _emailController,
              label: 'Email *',
              hint: 'staff@company.com',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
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
            ),
            const SizedBox(height: AppConstants.spacingMD),

            CustomTextField(
              controller: _departmentController,
              label: 'Department',
              hint: 'e.g., Sales, Design, Production',
              prefixIcon: Icons.business_outlined,
            ),
            const SizedBox(height: AppConstants.spacingMD),

            CustomTextField(
              controller: _positionController,
              label: 'Position',
              hint: 'e.g., Sales Executive, Designer',
              prefixIcon: Icons.work_outline,
            ),
            const SizedBox(height: AppConstants.spacingXL),

            Row(
              children: [
                Expanded(child: SecondaryButton(text: 'Cancel', onPressed: () => Navigator.pop(context))),
                const SizedBox(width: AppConstants.spacingMD),
                Expanded(child: PrimaryButton(text: 'Add Staff', isLoading: _isLoading, onPressed: _saveStaff)),
              ],
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom + AppConstants.spacingMD),
          ],
        ),
      ),
    );
  }

  Future<void> _saveStaff() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final storage = ref.read(storageServiceProvider);
      final newStaff = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        role: UserRole.staff,
        avatarUrl: '',
        createdAt: DateTime.now(),
        isActive: true,
        department: _departmentController.text.trim().isEmpty ? null : _departmentController.text.trim(),
        position: _positionController.text.trim().isEmpty ? null : _positionController.text.trim(),
      );

      await storage.saveUser(newStaff);
      ref.invalidate(staffUsersProvider);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Staff member added successfully'), backgroundColor: AppConstants.successColor),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add staff: $e'), backgroundColor: AppConstants.errorColor),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class _StaffDetailSheet extends StatelessWidget {
  final User member;
  final List<Task> tasks;

  const _StaffDetailSheet({required this.member, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final pendingTasks = tasks.where((t) => t.status == TaskStatus.pending || t.status == TaskStatus.inProgress).toList();
    final completedTasks = tasks.where((t) => t.status == TaskStatus.completed).toList();
    final overdueTasks = tasks.where((t) => t.isOverdue).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.9,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) => Container(
        padding: const EdgeInsets.all(AppConstants.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: AppConstants.primaryColor.withOpacity(0.1),
                  child: Text(
                    member.name.isNotEmpty ? member.name[0].toUpperCase() : 'U',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: AppConstants.primaryColor),
                  ),
                ),
                const SizedBox(width: AppConstants.spacingMD),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(member.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                      if (member.position != null) Text(member.position!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppConstants.textSecondary)),
                      if (member.department != null) Text(member.department!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppConstants.textSecondary)),
                    ],
                  ),
                ),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: AppConstants.spacingLG),

            // Contact Info
            Row(
              children: [
                Expanded(child: _buildContactItem(Icons.email_outlined, 'Email', member.email)),
                Expanded(child: _buildContactItem(Icons.phone_outlined, 'Phone', member.phone)),
              ],
            ),
            const SizedBox(height: AppConstants.spacingLG),

            // Stats
            Row(
              children: [
                Expanded(child: _buildStatCard('Total Tasks', tasks.length.toString(), Icons.assignment, AppConstants.primaryColor)),
                const SizedBox(width: AppConstants.spacingSM),
                Expanded(child: _buildStatCard('Active', pendingTasks.length.toString(), Icons.play_circle, AppConstants.primaryLight)),
                const SizedBox(width: AppConstants.spacingSM),
                Expanded(child: _buildStatCard('Completed', completedTasks.length.toString(), Icons.check_circle, AppConstants.successColor)),
                const SizedBox(width: AppConstants.spacingSM),
                Expanded(child: _buildStatCard('Overdue', overdueTasks.length.toString(), Icons.warning, AppConstants.errorColor)),
              ],
            ),
            const SizedBox(height: AppConstants.spacingLG),

            // Task List
            Expanded(
              child: DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    TabBar(
                      labelColor: AppConstants.primaryColor,
                      unselectedLabelColor: AppConstants.textSecondary,
                      indicatorColor: AppConstants.primaryColor,
                      tabs: const [
                        Tab(text: 'Active'),
                        Tab(text: 'Completed'),
                        Tab(text: 'Overdue'),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacingMD),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildTaskList(pendingTasks),
                          _buildTaskList(completedTasks),
                          _buildTaskList(overdueTasks),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppConstants.textSecondary),
            const SizedBox(width: 6),
            Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppConstants.textSecondary)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: color)),
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppConstants.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildTaskList(List<Task> tasks) {
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: AppConstants.textSecondary),
            const SizedBox(height: AppConstants.spacingMD),
            Text('No tasks', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppConstants.textSecondary)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Card(
          margin: const EdgeInsets.only(bottom: AppConstants.spacingSM),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: task.priority.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusSM),
              ),
              child: Icon(task.priority.icon, color: task.priority.color, size: 20),
            ),
            title: Text(task.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            subtitle: Text(
              task.dueDate != null ? 'Due: ${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}' : 'No due date',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppConstants.textSecondary),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: task.status.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              ),
              child: Text(
                task.status.displayName,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: task.status.color),
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              // Navigate to task detail
            },
          ),
        );
      },
    );
  }
}