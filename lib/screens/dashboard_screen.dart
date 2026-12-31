import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import '../widgets/stat_card.dart';
import '../widgets/task_card.dart';
import '../widgets/primary_button.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() => _selectedIndex = _tabController.index);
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
    final currentUser = ref.watch(currentUserProvider);
    final tasksAsync = ref.watch(allTasksProvider);
    final stats = ref.watch(managerTaskStatsProvider(currentUser?.id ?? ''));

    if (currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isManager = currentUser.role == UserRole.manager || currentUser.role == UserRole.admin;

    return Scaffold(
      appBar: _buildAppBar(context, currentUser, isManager),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(allTasksProvider);
          ref.invalidate(userNotificationsProvider(currentUser.id));
        },
        child: CustomScrollView(
          slivers: [
            // Stats Grid
            SliverToBoxAdapter(
              child: _buildStatsSection(stats, isManager),
            ),

            // Quick Actions (for managers)
            if (isManager) ...[
              SliverToBoxAdapter(
                child: _buildQuickActions(context),
              ),
            ],

            // Task Tabs
            SliverToBoxAdapter(
              child: _buildTabBar(),
            ),

            // Task Lists
            SliverFillRemaining(
              hasScrollBody: false,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTaskList(tasksAsync, TaskStatus.pending, isManager),
                  _buildTaskList(tasksAsync, TaskStatus.inProgress, isManager),
                  _buildTaskList(tasksAsync, TaskStatus.completed, isManager),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: isManager ? _buildFab(context) : null,
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, User user, bool isManager) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isManager ? 'Manager Dashboard' : 'My Tasks',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            user.name,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppConstants.textSecondary,
            ),
          ),
        ],
      ),
      actions: [
        IconButtonWidget(
          icon: Icons.notifications_outlined,
          onPressed: () => context.push('/notifications'),
          tooltip: 'Notifications',
        ),
        const SizedBox(width: AppConstants.spacingSM),
        PopupMenuButton<String>(
          icon: CircleAvatar(
            radius: 18,
            backgroundColor: AppConstants.primaryColor.withOpacity(0.1),
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
              style: const TextStyle(
                color: AppConstants.primaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
          onSelected: (value) {
            switch (value) {
              case 'profile':
                context.push('/profile');
                break;
              case 'settings':
                context.push('/settings');
                break;
              case 'logout':
                _handleLogout();
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'profile',
              child: ListTile(
                leading: Icon(Icons.person_outline),
                title: Text('Profile'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'settings',
              child: ListTile(
                leading: Icon(Icons.settings_outlined),
                title: Text('Settings'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'logout',
              child: ListTile(
                leading: Icon(Icons.logout, color: AppConstants.errorColor),
                title: Text('Logout', style: TextStyle(color: AppConstants.errorColor)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
        const SizedBox(width: AppConstants.spacingSM),
      ],
    );
  }

  Widget _buildStatsSection(ManagerTaskStats stats, bool isManager) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isManager ? 'Team Overview' : 'My Overview',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppConstants.spacingMD),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;
              final crossAxisCount = isWide ? 4 : 2;
              final childAspectRatio = isWide ? 1.3 : 1.1;

              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: childAspectRatio,
                crossAxisSpacing: AppConstants.spacingMD,
                mainAxisSpacing: AppConstants.spacingMD,
                children: [
                  StatCard(
                    title: 'Total Tasks',
                    value: isManager ? stats.totalAssigned.toString() : stats.total.toString(),
                    icon: Icons.assignment_outlined,
                    color: AppConstants.primaryColor,
                    trend: isManager ? '+12%' : '+5%',
                  ),
                  StatCard(
                    title: 'In Progress',
                    value: isManager ? stats.inProgress.toString() : stats.inProgress.toString(),
                    icon: Icons.play_circle_outline,
                    color: AppConstants.primaryLight,
                    trend: isManager ? '+3%' : '+2%',
                  ),
                  StatCard(
                    title: 'Completed',
                    value: isManager ? stats.completed.toString() : stats.completed.toString(),
                    icon: Icons.check_circle_outline,
                    color: AppConstants.successColor,
                    trend: isManager ? '+18%' : '+10%',
                  ),
                  StatCard(
                    title: isManager ? 'Overdue' : 'Due Soon',
                    value: isManager ? stats.overdue.toString() : stats.dueSoon.toString(),
                    icon: isManager ? Icons.warning_amber_outlined : Icons.schedule_outlined,
                    color: isManager ? AppConstants.errorColor : AppConstants.warningColor,
                    trend: isManager ? '-5%' : '+2%',
                    isNegativeTrend: isManager,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppConstants.spacingMD),
          Row(
            children: [
              Expanded(
                child: _buildActionCard(
                  context,
                  'Assign Task',
                  Icons.assignment_turned_in,
                  AppConstants.primaryColor,
                  () => context.push('/create-task'),
                ),
              ),
              const SizedBox(width: AppConstants.spacingMD),
              Expanded(
                child: _buildActionCard(
                  context,
                  'View Staff',
                  Icons.people_outline,
                  AppConstants.secondaryColor,
                  () => context.push('/staff'),
                ),
              ),
              const SizedBox(width: AppConstants.spacingMD),
              Expanded(
                child: _buildActionCard(
                  context,
                  'Reports',
                  Icons.analytics_outlined,
                  AppConstants.accentColor,
                  () {
                    // TODO: Navigate to reports
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusMD),
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingMD),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: AppConstants.spacingSM),
            Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingMD,
        vertical: AppConstants.spacingSM,
      ),
      decoration: BoxDecoration(
        color: AppConstants.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppConstants.primaryColor,
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: AppConstants.textSecondary,
        labelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        tabs: const [
          Tab(text: 'Pending'),
          Tab(text: 'In Progress'),
          Tab(text: 'Completed'),
        ],
      ),
    );
  }

  Widget _buildTaskList(
    AsyncValue<List<Task>> tasksAsync,
    TaskStatus status,
    bool isManager,
  ) {
    return tasksAsync.when(
      data: (tasks) {
        final filteredTasks = isManager
            ? tasks.where((t) => t.status == status && t.assignedById == ref.read(currentUserProvider)?.id).toList()
            : tasks.where((t) => t.status == status && t.assignedToId == ref.read(currentUserProvider)?.id).toList();

        if (filteredTasks.isEmpty) {
          return _buildEmptyState(status);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppConstants.spacingMD),
          itemCount: filteredTasks.length,
          itemBuilder: (context, index) {
            final task = filteredTasks[index];
            return TaskCard(
              task: task,
              isManager: isManager,
              onTap: () => context.push('/task-detail', extra: {'taskId': task.id}),
            );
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
            Text(
              'Failed to load tasks',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppConstants.spacingSM),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppConstants.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.spacingLG),
            PrimaryButton(
              text: 'Retry',
              onPressed: () => ref.invalidate(allTasksProvider),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(TaskStatus status) {
    IconData icon;
    String title;
    String subtitle;

    switch (status) {
      case TaskStatus.pending:
        icon = Icons.assignment_outlined;
        title = 'No Pending Tasks';
        subtitle = 'Tasks assigned to you will appear here';
        break;
      case TaskStatus.inProgress:
        icon = Icons.play_circle_outline;
        title = 'No Active Tasks';
        subtitle = 'Start working on a pending task to see it here';
        break;
      case TaskStatus.completed:
        icon = Icons.check_circle_outline;
        title = 'No Completed Tasks';
        subtitle = 'Completed tasks will be shown here';
        break;
      default:
        icon = Icons.inbox_outlined;
        title = 'No Tasks';
        subtitle = 'Tasks will appear here when assigned';
    }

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
              child: Icon(icon, size: 50, color: AppConstants.primaryColor),
            ),
            const SizedBox(height: AppConstants.spacingLG),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppConstants.spacingSM),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppConstants.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFab(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => context.push('/create-task'),
      icon: const Icon(Icons.add),
      label: const Text('New Task'),
      backgroundColor: AppConstants.primaryColor,
      foregroundColor: Colors.white,
      elevation: AppConstants.elevationMD,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return NavigationBar(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) {
        setState(() => _selectedIndex = index);
        switch (index) {
          case 0:
            // Already on dashboard
            break;
          case 1:
            context.push('/tasks');
            break;
          case 2:
            context.push('/staff');
            break;
          case 3:
            context.push('/profile');
            break;
        }
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.assignment_outlined),
          selectedIcon: Icon(Icons.assignment),
          label: 'Tasks',
        ),
        NavigationDestination(
          icon: Icon(Icons.people_outline),
          selectedIcon: Icon(Icons.people),
          label: 'Staff',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          PrimaryButton(
            text: 'Logout',
            onPressed: () => Navigator.pop(context, true),
            backgroundColor: AppConstants.errorColor,
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(currentUserProvider.notifier).clearCurrentUser();
      if (mounted) {
        context.go('/login');
      }
    }
  }
}