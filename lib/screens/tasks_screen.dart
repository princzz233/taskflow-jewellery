import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import '../widgets/task_card.dart';
import '../widgets/primary_button.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  TaskStatus? _filterStatus;
  TaskPriority? _filterPriority;
  String? _filterAssignee;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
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
    final isManager = currentUser?.role == UserRole.manager || currentUser?.role == UserRole.admin;

    if (currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Tasks'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          dividerColor: Colors.transparent,
          indicatorColor: AppConstants.primaryColor,
          labelColor: AppConstants.primaryColor,
          unselectedLabelColor: AppConstants.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w400, fontSize: 13),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Pending'),
            Tab(text: 'In Progress'),
            Tab(text: 'Completed'),
            Tab(text: 'Overdue'),
          ],
        ),
        actions: [
          IconButtonWidget(
            icon: Icons.filter_list_outlined,
            onPressed: _showFilterDialog,
            tooltip: 'Filter',
          ),
          if (isManager)
            IconButtonWidget(
              icon: Icons.add,
              onPressed: () => context.push('/create-task'),
              tooltip: 'Create Task',
            ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTaskList(tasksAsync, null, isManager, currentUser.id),
          _buildTaskList(tasksAsync, TaskStatus.pending, isManager, currentUser.id),
          _buildTaskList(tasksAsync, TaskStatus.inProgress, isManager, currentUser.id),
          _buildTaskList(tasksAsync, TaskStatus.completed, isManager, currentUser.id),
          _buildTaskList(tasksAsync, TaskStatus.pending, isManager, currentUser.id, showOverdueOnly: true),
        ],
      ),
      floatingActionButton: isManager
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/create-task'),
              icon: const Icon(Icons.add),
              label: const Text('New Task'),
            )
          : null,
    );
  }

  Widget _buildTaskList(
    AsyncValue<List<Task>> tasksAsync,
    TaskStatus? status,
    bool isManager,
    String currentUserId, {
    bool showOverdueOnly = false,
  }) {
    return tasksAsync.when(
      data: (tasks) {
        var filteredTasks = tasks;

        // Filter by role
        if (isManager) {
          filteredTasks = filteredTasks.where((t) => t.assignedById == currentUserId).toList();
        } else {
          filteredTasks = filteredTasks.where((t) => t.assignedToId == currentUserId).toList();
        }

        // Filter by status
        if (status != null) {
          if (showOverdueOnly) {
            filteredTasks = filteredTasks.where((t) => t.isOverdue).toList();
          } else {
            filteredTasks = filteredTasks.where((t) => t.status == status).toList();
          }
        }

        // Apply additional filters
        if (_filterPriority != null) {
          filteredTasks = filteredTasks.where((t) => t.priority == _filterPriority).toList();
        }
        if (_filterAssignee != null && isManager) {
          filteredTasks = filteredTasks.where((t) => t.assignedToId == _filterAssignee).toList();
        }

        // Sort: overdue first, then by due date, then by priority
        filteredTasks.sort((a, b) {
          if (a.isOverdue != b.isOverdue) return a.isOverdue ? -1 : 1;
          if (a.dueDate != null && b.dueDate != null) return a.dueDate!.compareTo(b.dueDate!);
          if (a.dueDate != null) return -1;
          if (b.dueDate != null) return 1;
          return b.priority.index.compareTo(a.priority.index);
        });

        if (filteredTasks.isEmpty) {
          return _buildEmptyState(status, showOverdueOnly);
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(allTasksProvider),
          child: ListView.builder(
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
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppConstants.errorColor),
            const SizedBox(height: AppConstants.spacingMD),
            Text('Failed to load tasks', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppConstants.spacingSM),
            Text(error.toString(), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppConstants.textSecondary)),
            const SizedBox(height: AppConstants.spacingLG),
            PrimaryButton(text: 'Retry', onPressed: () => ref.invalidate(allTasksProvider)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(TaskStatus? status, bool showOverdueOnly) {
    IconData icon;
    String title;
    String subtitle;

    if (showOverdueOnly) {
      icon = Icons.warning_amber_outlined;
      title = 'No Overdue Tasks';
      subtitle = 'Great! All tasks are on track';
    } else {
      switch (status) {
        case TaskStatus.pending:
          icon = Icons.assignment_outlined;
          title = 'No Pending Tasks';
          subtitle = 'Tasks will appear here when assigned';
          break;
        case TaskStatus.inProgress:
          icon = Icons.play_circle_outline;
          title = 'No Active Tasks';
          subtitle = 'Start a pending task to see it here';
          break;
        case TaskStatus.completed:
          icon = Icons.check_circle_outline;
          title = 'No Completed Tasks';
          subtitle = 'Completed tasks will be shown here';
          break;
        default:
          icon = Icons.assignment_outlined;
          title = 'No Tasks';
          subtitle = 'Tasks will appear here';
      }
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
            Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppConstants.spacingSM),
            Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppConstants.textSecondary), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusLG)),
      ),
      builder: (context) => _FilterBottomSheet(
        currentPriority: _filterPriority,
        currentAssignee: _filterAssignee,
        onApply: (priority, assignee) {
          setState(() {
            _filterPriority = priority;
            _filterAssignee = assignee;
          });
          Navigator.pop(context);
        },
        onClear: () {
          setState(() {
            _filterPriority = null;
            _filterAssignee = null;
          });
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _FilterBottomSheet extends ConsumerWidget {
  final TaskPriority? currentPriority;
  final String? currentAssignee;
  final void Function(TaskPriority?, String?) onApply;
  final VoidCallback onClear;

  const _FilterBottomSheet({
    required this.currentPriority,
    required this.currentAssignee,
    required this.onApply,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staffAsync = ref.watch(staffUsersProvider);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: AppConstants.spacingLG,
        right: AppConstants.spacingLG,
        top: AppConstants.spacingLG,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Filters', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              TextButton(onPressed: onClear, child: const Text('Clear All')),
            ],
          ),
          const SizedBox(height: AppConstants.spacingLG),

          // Priority Filter
          Text('Priority', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: AppConstants.spacingSM),
          Wrap(
            spacing: AppConstants.spacingSM,
            runSpacing: AppConstants.spacingSM,
            children: [
              _buildFilterChip(context, 'All', currentPriority == null, () => onApply(null, currentAssignee)),
              ...TaskPriority.values.map((p) => _buildFilterChip(
                context,
                p.displayName,
                currentPriority == p,
                () => onApply(p, currentAssignee),
              )),
            ],
          ),
          const SizedBox(height: AppConstants.spacingLG),

          // Assignee Filter (for managers)
          staffAsync.when(
            data: (staff) {
              if (staff.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Assignee', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppConstants.spacingSM),
                  Wrap(
                    spacing: AppConstants.spacingSM,
                    runSpacing: AppConstants.spacingSM,
                    children: [
                      _buildFilterChip(context, 'All', currentAssignee == null, () => onApply(currentPriority, null)),
                      ...staff.map((s) => _buildFilterChip(
                        context,
                        s.name,
                        currentAssignee == s.id,
                        () => onApply(currentPriority, s.id),
                      )),
                    ],
                  ),
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          const SizedBox(height: AppConstants.spacingXL),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(text: 'Cancel', onPressed: () => Navigator.pop(context)),
              ),
              const SizedBox(width: AppConstants.spacingMD),
              Expanded(
                child: PrimaryButton(text: 'Apply', onPressed: () => onApply(currentPriority, currentAssignee)),
              ),
            ],
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + AppConstants.spacingMD),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, String label, bool selected, VoidCallback onTap) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppConstants.primaryColor.withOpacity(0.2),
      checkmarkColor: AppConstants.primaryColor,
      labelStyle: TextStyle(
        color: selected ? AppConstants.primaryColor : AppConstants.textPrimary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
      side: BorderSide(color: selected ? AppConstants.primaryColor : const Color(0xFFE5E7EB)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusFull)),
    );
  }
}