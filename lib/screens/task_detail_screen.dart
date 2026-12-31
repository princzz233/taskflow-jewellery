import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../models/notification.dart';
import '../providers/app_providers.dart';
import '../widgets/primary_button.dart';
import '../services/notification_service.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  final String? taskId;

  const TaskDetailScreen({super.key, this.taskId});

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  Task? _task;
  User? _assignee;
  User? _assigner;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTask();
  }

  Future<void> _loadTask() async {
    setState(() => _isLoading = true);
    final taskId = widget.taskId;
    if (taskId != null) {
      final tasks = ref.read(storageServiceProvider).getAllTasks();
      _task = tasks.firstWhere((t) => t.id == taskId, orElse: () => throw Exception('Task not found'));

      final users = ref.read(storageServiceProvider).getAllUsers();
      _assignee = users.firstWhere((u) => u.id == _task!.assignedToId, orElse: () => User(
        id: _task!.assignedToId,
        name: 'Unknown',
        email: '',
        phone: '',
        role: UserRole.staff,
        avatarUrl: '',
        createdAt: DateTime.now(),
        isActive: true,
      ));
      _assigner = users.firstWhere((u) => u.id == _task!.assignedById, orElse: () => User(
        id: _task!.assignedById,
        name: 'Unknown',
        email: '',
        phone: '',
        role: UserRole.manager,
        avatarUrl: '',
        createdAt: DateTime.now(),
        isActive: true,
      ));
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final isManager = currentUser?.role == UserRole.manager || currentUser?.role == UserRole.admin;
    final isAssignee = currentUser?.id == _task?.assignedToId;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_task == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Task Not Found')),
        body: const Center(child: Text('Task not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_task!.title),
        actions: [
          if (isManager || isAssignee)
            IconButtonWidget(
              icon: Icons.edit_outlined,
              onPressed: () => context.push('/create-task', extra: {'task': _task}),
              tooltip: 'Edit Task',
            ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              if (_task!.status != TaskStatus.completed)
                const PopupMenuItem(
                  value: 'complete',
                  child: ListTile(
                    leading: Icon(Icons.check_circle, color: AppConstants.successColor),
                    title: Text('Mark Complete'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              if (_task!.status == TaskStatus.inProgress)
                const PopupMenuItem(
                  value: 'pause',
                  child: ListTile(
                    leading: Icon(Icons.pause_circle, color: AppConstants.warningColor),
                    title: Text('Put On Hold'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              if (_task!.status == TaskStatus.pending || _task!.status == TaskStatus.onHold)
                const PopupMenuItem(
                  value: 'start',
                  child: ListTile(
                    leading: Icon(Icons.play_circle, color: AppConstants.primaryColor),
                    title: Text('Start Task'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'share',
                child: ListTile(
                  leading: Icon(Icons.share_outlined),
                  title: Text('Share Task'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'duplicate',
                child: ListTile(
                  leading: Icon(Icons.content_copy_outlined),
                  title: Text('Duplicate'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadTask,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.spacingMD),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status & Priority Header
                    _buildStatusHeader(),
                    const SizedBox(height: AppConstants.spacingLG),

                    // Description
                    _buildSection('Description', _task!.description),
                    const SizedBox(height: AppConstants.spacingLG),

                    // Assignee & Assigner
                    _buildPeopleSection(),
                    const SizedBox(height: AppConstants.spacingLG),

                    // Timeline
                    _buildTimelineSection(),
                    const SizedBox(height: AppConstants.spacingLG),

                    // Due Date
                    if (_task!.dueDate != null) ...[
                      _buildDueDateSection(),
                      const SizedBox(height: AppConstants.spacingLG),
                    ],

                    // Checklist
                    if (_task!.checklist.isNotEmpty) ...[
                      _buildChecklistSection(),
                      const SizedBox(height: AppConstants.spacingLG),
                    ],

                    // Notes
                    if (_task!.notes != null && _task!.notes!.isNotEmpty) ...[
                      _buildSection('Notes', _task!.notes!),
                      const SizedBox(height: AppConstants.spacingLG),
                    ],

                    // Hours
                    if (_task!.estimatedHours != null || _task!.actualHours != null) ...[
                      _buildHoursSection(),
                      const SizedBox(height: AppConstants.spacingLG),
                    ],

                    // Action Buttons (for assignee)
                    if (isAssignee && _task!.status != TaskStatus.completed) ...[
                      _buildActionButtons(),
                      const SizedBox(height: AppConstants.spacingLG),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatusHeader() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      decoration: BoxDecoration(
        color: _task!.status.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        border: Border.all(color: _task!.status.color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingSM),
            decoration: BoxDecoration(
              color: _task!.status.color,
              borderRadius: BorderRadius.circular(AppConstants.radiusSM),
            ),
            child: Icon(_task!.status.icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: AppConstants.spacingMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _task!.status.displayName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: _task!.status.color,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    _buildPriorityChip(_task!.priority),
                    const SizedBox(width: AppConstants.spacingSM),
                    if (_task!.isOverdue)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spacingXS,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppConstants.errorColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                        ),
                        child: Text(
                          'OVERDUE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppConstants.errorColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (_task!.progress > 0 && _task!.progress < 1)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${(_task!.progress * 100).toInt()}%',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: _task!.status.color,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingSM),
                SizedBox(
                  width: 80,
                  child: LinearProgressIndicator(
                    value: _task!.progress,
                    backgroundColor: _task!.status.color.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(_task!.status.color),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPriorityChip(TaskPriority priority) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingXS, vertical: 2),
      decoration: BoxDecoration(
        color: priority.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(priority.icon, size: 10, color: priority.color),
          const SizedBox(width: 4),
          Text(
            priority.displayName,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: priority.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppConstants.spacingSM),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppConstants.spacingMD),
          decoration: BoxDecoration(
            color: AppConstants.backgroundColor,
            borderRadius: BorderRadius.circular(AppConstants.radiusMD),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Text(content, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }

  Widget _buildPeopleSection() {
    return Row(
      children: [
        Expanded(child: _buildPersonCard('Assigned To', _assignee!, AppConstants.primaryColor)),
        const SizedBox(width: AppConstants.spacingMD),
        Expanded(child: _buildPersonCard('Assigned By', _assigner!, AppConstants.secondaryColor)),
      ],
    );
  }

  Widget _buildPersonCard(String label, User user, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingXS),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusSM),
                ),
                child: Icon(Icons.person, color: color, size: 16),
              ),
              const SizedBox(width: AppConstants.spacingSM),
              Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMD),
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: color.withOpacity(0.1),
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                  style: TextStyle(fontWeight: FontWeight.w600, color: color),
                ),
              ),
              const SizedBox(width: AppConstants.spacingSM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    if (user.position != null)
                      Text(user.position!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppConstants.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Timeline', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppConstants.spacingMD),
        _buildTimelineItem(
          'Created',
          _formatDateTime(_task!.createdAt),
          Icons.add_circle_outline,
          AppConstants.primaryColor,
          isFirst: true,
        ),
        if (_task!.status == TaskStatus.inProgress || _task!.status == TaskStatus.completed)
          _buildTimelineItem(
            'Started',
            _formatDateTime(_task!.updatedAt),
            Icons.play_circle_outline,
            AppConstants.primaryLight,
          ),
        if (_task!.status == TaskStatus.completed)
          _buildTimelineItem(
            'Completed',
            _formatDateTime(_task!.completedAt ?? _task!.updatedAt),
            Icons.check_circle,
            AppConstants.successColor,
            isLast: true,
          ),
        if (_task!.status == TaskStatus.cancelled)
          _buildTimelineItem(
            'Cancelled',
            _formatDateTime(_task!.updatedAt),
            Icons.cancel,
            AppConstants.errorColor,
            isLast: true,
          ),
        if (_task!.status == TaskStatus.onHold)
          _buildTimelineItem(
            'On Hold',
            _formatDateTime(_task!.updatedAt),
            Icons.pause_circle,
            AppConstants.warningColor,
          ),
      ],
    );
  }

  Widget _buildTimelineItem(String title, String time, IconData icon, Color color, {bool isFirst = false, bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(left: AppConstants.spacingMD, bottom: isLast ? 0 : AppConstants.spacingLG),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: color.withOpacity(0.3),
                    margin: const EdgeInsets.only(top: 4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppConstants.spacingMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                Text(time, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppConstants.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDueDateSection() {
    final isOverdue = _task!.isOverdue;
    final color = isOverdue ? AppConstants.errorColor : AppConstants.warningColor;
    final icon = isOverdue ? Icons.warning_amber : Icons.schedule;

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingSM),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(AppConstants.radiusSM)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: AppConstants.spacingMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOverdue ? 'Overdue' : 'Due Date',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color, fontWeight: FontWeight.w600),
                ),
                Text(
                  '${_task!.dueDate!.day}/${_task!.dueDate!.month}/${_task!.dueDate!.year}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Checklist', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text(
              '${_task!.completedChecklistItems.length}/${_task!.checklist.length}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppConstants.primaryColor, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingMD),
        Column(
          children: _task!.checklist.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isCompleted = _task!.completedChecklistItems.contains(item);

            return Container(
              margin: const EdgeInsets.only(bottom: AppConstants.spacingSM),
              padding: const EdgeInsets.all(AppConstants.spacingMD),
              decoration: BoxDecoration(
                color: isCompleted ? AppConstants.successColor.withOpacity(0.05) : AppConstants.backgroundColor,
                borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                border: Border.all(
                  color: isCompleted ? AppConstants.successColor.withOpacity(0.3) : const Color(0xFFE5E7EB),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isCompleted ? Icons.check_box : Icons.check_box_outline_blank,
                    color: isCompleted ? AppConstants.successColor : AppConstants.textSecondary,
                    size: 24,
                  ),
                  const SizedBox(width: AppConstants.spacingMD),
                  Expanded(
                    child: Text(
                      item,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                        color: isCompleted ? AppConstants.textSecondary : AppConstants.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        if (_task!.status != TaskStatus.completed && _task!.remainingChecklistCount > 0)
          Padding(
            padding: const EdgeInsets.only(top: AppConstants.spacingMD),
            child: PrimaryButton(
              text: 'Mark All Complete',
              icon: Icons.checklist,
              onPressed: _completeAllChecklist,
            ),
          ),
      ],
    );
  }

  Widget _buildHoursSection() {
    return Row(
      children: [
        if (_task!.estimatedHours != null)
          Expanded(child: _buildHourCard('Estimated', _task!.estimatedHours!, Icons.schedule_outlined, AppConstants.primaryColor)),
        if (_task!.estimatedHours != null && _task!.actualHours != null)
          const SizedBox(width: AppConstants.spacingMD),
        if (_task!.actualHours != null)
          Expanded(child: _buildHourCard('Actual', _task!.actualHours!, Icons.timer_outlined, AppConstants.secondaryColor)),
      ],
    );
  }

  Widget _buildHourCard(String label, int hours, IconData icon, Color color) {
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
          const SizedBox(height: AppConstants.spacingSM),
          Text('$hours hrs', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: color)),
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppConstants.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        if (_task!.status == TaskStatus.pending) ...[
          PrimaryButton(
            text: 'Start Task',
            icon: Icons.play_arrow,
            onPressed: () => _updateStatus(TaskStatus.inProgress),
          ),
          const SizedBox(height: AppConstants.spacingMD),
        ],
        if (_task!.status == TaskStatus.inProgress) ...[
          PrimaryButton(
            text: 'Complete Task',
            icon: Icons.check_circle,
            onPressed: () => _updateStatus(TaskStatus.completed),
          ),
          const SizedBox(height: AppConstants.spacingMD),
          SecondaryButton(
            text: 'Put On Hold',
            icon: Icons.pause_circle,
            onPressed: () => _updateStatus(TaskStatus.onHold),
          ),
        ],
        if (_task!.status == TaskStatus.onHold) ...[
          PrimaryButton(
            text: 'Resume Task',
            icon: Icons.play_arrow,
            onPressed: () => _updateStatus(TaskStatus.inProgress),
          ),
        ],
      ],
    );
  }

  Future<void> _updateStatus(TaskStatus newStatus) async {
    if (_task == null) return;

    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    setState(() => _isLoading = true);

    try {
      final updatedTask = _task!.copyWith(
        status: newStatus,
        updatedAt: DateTime.now(),
        completedAt: newStatus == TaskStatus.completed ? DateTime.now() : _task!.completedAt,
        completedChecklistItems: newStatus == TaskStatus.completed ? _task!.checklist : _task!.completedChecklistItems,
      );

      await ref.read(allTasksProvider.notifier).updateTask(updatedTask);

      // Send notification to manager if task completed
      if (newStatus == TaskStatus.completed && _task!.assignedById != currentUser.id) {
        await ref.read(notificationServiceProvider).notifyTaskCompleted(
          taskId: _task!.id,
          taskTitle: _task!.title,
          managerId: _task!.assignedById,
          staffName: currentUser.name,
        );

        // Check if checklist was completed
        if (_task!.checklist.isNotEmpty && _task!.completedChecklistItems.length < _task!.checklist.length) {
          await ref.read(notificationServiceProvider).notifyChecklistCompleted(
            taskId: _task!.id,
            taskTitle: _task!.title,
            managerId: _task!.assignedById,
            staffName: currentUser.name,
          );
        }
      }

      if (mounted) {
        _loadTask();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Task marked as ${newStatus.displayName}'),
            backgroundColor: AppConstants.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update task: $e'), backgroundColor: AppConstants.errorColor),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _completeAllChecklist() async {
    if (_task == null) return;

    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    setState(() => _isLoading = true);

    try {
      final updatedTask = _task!.copyWith(
        completedChecklistItems: _task!.checklist,
        updatedAt: DateTime.now(),
      );

      await ref.read(allTasksProvider.notifier).updateTask(updatedTask);

      // Notify manager
      if (_task!.assignedById != currentUser.id) {
        await ref.read(notificationServiceProvider).notifyChecklistCompleted(
          taskId: _task!.id,
          taskTitle: _task!.title,
          managerId: _task!.assignedById,
          staffName: currentUser.name,
        );
      }

      if (mounted) {
        _loadTask();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All checklist items completed!'), backgroundColor: AppConstants.successColor),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to complete checklist: $e'), backgroundColor: AppConstants.errorColor),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'complete':
        _updateStatus(TaskStatus.completed);
        break;
      case 'start':
        _updateStatus(TaskStatus.inProgress);
        break;
      case 'pause':
        _updateStatus(TaskStatus.onHold);
        break;
      case 'share':
        // TODO: Implement share
        break;
      case 'duplicate':
        // TODO: Implement duplicate
        break;
    }
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}