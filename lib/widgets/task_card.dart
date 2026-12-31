import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TaskCard extends ConsumerWidget {
  final Task task;
  final bool isManager;
  final VoidCallback? onTap;
  final VoidCallback? onStatusChange;

  const TaskCard({
    super.key,
    required this.task,
    required this.isManager,
    this.onTap,
    this.onStatusChange,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignee = ref.watch(allUsersProvider).when(
      data: (users) => users.firstWhere(
        (u) => u.id == task.assignedToId,
        orElse: () => User(
          id: task.assignedToId,
          name: 'Unknown',
          email: '',
          phone: '',
          role: UserRole.staff,
          avatarUrl: '',
          createdAt: DateTime.now(),
          isActive: true,
        ),
      ),
      loading: () => null,
      error: (_, __) => null,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingMD),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Title, Priority, Status
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppConstants.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: AppConstants.spacingXS),
                          Text(
                            task.description,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppConstants.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingSM),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildPriorityChip(task.priority),
                      const SizedBox(height: AppConstants.spacingXS),
                      _buildStatusChip(task.status),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.spacingMD),

              // Progress Bar (if has checklist)
              if (task.checklist.isNotEmpty) ...[
                _buildProgressBar(context),
                const SizedBox(height: AppConstants.spacingMD),
              ],

              // Footer: Assignee, Due Date, Actions
              Row(
                children: [
                  // Assignee Avatar
                  if (assignee != null) ...[
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: AppConstants.primaryColor.withOpacity(0.1),
                      child: Text(
                        assignee.name.isNotEmpty ? assignee.name[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacingSM),
                    Expanded(
                      child: Text(
                        isManager ? 'Assigned to: ${assignee.name}' : 'Assigned by: ${assignee.name}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppConstants.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],

                  // Due Date
                  if (task.dueDate != null) ...[
                    const SizedBox(width: AppConstants.spacingMD),
                    _buildDueDateChip(context, task.dueDate!),
                  ],
                ],
              ),

              // Action Buttons (for staff)
              if (!isManager && task.status != TaskStatus.completed) ...[
                const SizedBox(height: AppConstants.spacingMD),
                _buildActionButtons(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityChip(TaskPriority priority) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSM,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: priority.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        border: Border.all(color: priority.color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(priority.icon, size: 12, color: priority.color),
          const SizedBox(width: 4),
          Text(
            priority.displayName,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: priority.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(TaskStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSM,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: status.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        border: Border.all(color: status.color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 12, color: status.color),
          const SizedBox(width: 4),
          Text(
            status.displayName,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Checklist Progress',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppConstants.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${task.completedChecklistItems.length}/${task.checklist.length}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppConstants.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingXS),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          child: LinearProgressIndicator(
            value: task.progress,
            backgroundColor: AppConstants.primaryColor.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(
              task.status == TaskStatus.completed
                  ? AppConstants.successColor
                  : AppConstants.primaryColor,
            ),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildDueDateChip(BuildContext context, DateTime dueDate) {
    final now = DateTime.now();
    final isOverdue = dueDate.isBefore(now) && task.status != TaskStatus.completed;
    final isDueSoon = dueDate.isAfter(now) && dueDate.isBefore(now.add(const Duration(days: 3)));

    Color chipColor;
    IconData chipIcon;

    if (isOverdue) {
      chipColor = AppConstants.errorColor;
      chipIcon = Icons.warning_amber;
    } else if (isDueSoon) {
      chipColor = AppConstants.warningColor;
      chipIcon = Icons.schedule;
    } else {
      chipColor = AppConstants.successColor;
      chipIcon = Icons.event_available;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSM,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        border: Border.all(color: chipColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(chipIcon, size: 12, color: chipColor),
          const SizedBox(width: 4),
          Text(
            _formatDueDate(dueDate),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: chipColor,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDueDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(date.year, date.month, date.day);

    if (due == today) {
      return 'Today';
    } else if (due == today.add(const Duration(days: 1))) {
      return 'Tomorrow';
    } else if (due == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        if (task.status == TaskStatus.pending) ...[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _updateStatus(TaskStatus.inProgress),
              icon: const Icon(Icons.play_arrow, size: 18),
              label: const Text('Start'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppConstants.primaryColor,
                side: const BorderSide(color: AppConstants.primaryColor),
                padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingSM),
              ),
            ),
          ),
          const SizedBox(width: AppConstants.spacingSM),
        ],
        if (task.status == TaskStatus.inProgress) ...[
          Expanded(
            child: PrimaryButton(
              text: 'Complete',
              icon: Icons.check,
              onPressed: () => _updateStatus(TaskStatus.completed),
              height: 40,
            ),
          ),
          const SizedBox(width: AppConstants.spacingSM),
        ],
        if (task.checklist.isNotEmpty) ...[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                // Navigate to checklist
              },
              icon: const Icon(Icons.checklist, size: 18),
              label: const Text('Checklist'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppConstants.textSecondary,
                side: const BorderSide(color: Color(0xFFE5E7EB)),
                padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingSM),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _updateStatus(TaskStatus newStatus) async {
    // This would be handled by a provider in a real app
    onStatusChange?.call();
  }
}