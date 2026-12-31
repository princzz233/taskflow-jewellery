import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';

class CreateTaskScreen extends ConsumerStatefulWidget {
  final Task? editTask;
  final String? assigneeId;

  const CreateTaskScreen({
    super.key,
    this.editTask,
    this.assigneeId,
  });

  @override
  ConsumerState<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends ConsumerState<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();
  final _estimatedHoursController = TextEditingController();

  TaskPriority _priority = TaskPriority.medium;
  DateTime? _dueDate;
  List<String> _checklistItems = [];
  final _checklistController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.editTask != null) {
      _titleController.text = widget.editTask!.title;
      _descriptionController.text = widget.editTask!.description;
      _notesController.text = widget.editTask!.notes ?? '';
      _estimatedHoursController.text = widget.editTask!.estimatedHours?.toString() ?? '';
      _priority = widget.editTask!.priority;
      _dueDate = widget.editTask!.dueDate;
      _checklistItems = List.from(widget.editTask!.checklist);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    _estimatedHoursController.dispose();
    _checklistController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final staffAsync = ref.watch(staffUsersProvider);
    final isEditing = widget.editTask != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Task' : 'Create Task'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (isEditing)
            TextButton.icon(
              onPressed: _isLoading ? null : _deleteTask,
              icon: const Icon(Icons.delete_outline, color: AppConstants.errorColor),
              label: Text('Delete', style: TextStyle(color: AppConstants.errorColor)),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacingMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Info Section
              _buildSectionHeader('Task Details'),
              const SizedBox(height: AppConstants.spacingMD),

              CustomTextField(
                controller: _titleController,
                label: 'Task Title *',
                hint: 'Enter task title',
                prefixIcon: Icons.title,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Task title is required';
                  }
                  if (value.trim().length < 3) {
                    return 'Title must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppConstants.spacingMD),

              CustomTextField(
                controller: _descriptionController,
                label: 'Description *',
                hint: 'Describe the task in detail',
                prefixIcon: Icons.description_outlined,
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Description is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppConstants.spacingLG),

              // Assignee (for managers)
              if (currentUser?.role == UserRole.manager || currentUser?.role == UserRole.admin) ...[
                _buildSectionHeader('Assignee'),
                const SizedBox(height: AppConstants.spacingMD),
                staffAsync.when(
                  data: (staff) => _buildAssigneeDropdown(staff),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const Text('Failed to load staff'),
                ),
                const SizedBox(height: AppConstants.spacingLG),
              ],

              // Priority & Due Date Row
              _buildSectionHeader('Priority & Timeline'),
              const SizedBox(height: AppConstants.spacingMD),
              Row(
                children: [
                  Expanded(child: _buildPrioritySelector()),
                  const SizedBox(width: AppConstants.spacingMD),
                  Expanded(child: _buildDueDateSelector()),
                ],
              ),
              const SizedBox(height: AppConstants.spacingLG),

              // Estimated Hours
              CustomTextField(
                controller: _estimatedHoursController,
                label: 'Estimated Hours',
                hint: 'e.g., 4',
                prefixIcon: Icons.schedule_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppConstants.spacingLG),

              // Checklist Section
              _buildSectionHeader('Checklist'),
              const SizedBox(height: AppConstants.spacingSM),
              Text(
                'Break down the task into smaller steps',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppConstants.textSecondary,
                ),
              ),
              const SizedBox(height: AppConstants.spacingMD),
              _buildChecklistInput(),
              const SizedBox(height: AppConstants.spacingMD),
              if (_checklistItems.isNotEmpty) _buildChecklistDisplay(),
              const SizedBox(height: AppConstants.spacingLG),

              // Notes Section
              _buildSectionHeader('Additional Notes (Optional)'),
              const SizedBox(height: AppConstants.spacingMD),
              CustomTextField(
                controller: _notesController,
                label: 'Notes',
                hint: 'Any additional information...',
                prefixIcon: Icons.note_outlined,
                maxLines: 3,
              ),
              const SizedBox(height: AppConstants.spacingXXL),

              // Action Buttons
              Row(
                children: [
                  if (isEditing) ...[
                    Expanded(
                      child: SecondaryButton(
                        text: 'Cancel',
                        onPressed: () => context.pop(),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacingMD),
                  ],
                  Expanded(
                    flex: isEditing ? 1 : 2,
                    child: PrimaryButton(
                      text: isEditing ? 'Update Task' : 'Create Task',
                      isLoading: _isLoading,
                      onPressed: _saveTask,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: AppConstants.textPrimary,
      ),
    );
  }

  Widget _buildAssigneeDropdown(List<User> staff) {
    final selectedAssignee = widget.assigneeId ??
        (widget.editTask != null ? widget.editTask!.assignedToId : null);

    return DropdownButtonFormField<String>(
      value: selectedAssignee,
      decoration: InputDecoration(
        labelText: 'Assign To *',
        prefixIcon: const Icon(Icons.person_outline, color: AppConstants.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        ),
      ),
      items: staff.map((user) => DropdownMenuItem(
        value: user.id,
        child: Text(user.name),
      )).toList(),
      onChanged: (value) {
        // The value is captured in the form
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select an assignee';
        }
        return null;
      },
    );
  }

  Widget _buildPrioritySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Priority', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: AppConstants.spacingSM),
        Wrap(
          spacing: AppConstants.spacingSM,
          runSpacing: AppConstants.spacingSM,
          children: TaskPriority.values.map((priority) {
            final isSelected = _priority == priority;
            return FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(priority.icon, size: 16, color: isSelected ? Colors.white : priority.color),
                  const SizedBox(width: 6),
                  Text(priority.displayName),
                ],
              ),
              selected: isSelected,
              onSelected: (_) => setState(() => _priority = priority),
              selectedColor: priority.color,
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : priority.color,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
              side: BorderSide(color: isSelected ? priority.color : priority.color.withOpacity(0.3)),
              backgroundColor: priority.color.withOpacity(0.1),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDueDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Due Date', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: AppConstants.spacingSM),
        InkWell(
          onTap: _pickDueDate,
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingMD,
              vertical: AppConstants.spacingMD,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(AppConstants.radiusMD),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  color: _dueDate != null ? AppConstants.primaryColor : AppConstants.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: AppConstants.spacingSM),
                Text(
                  _dueDate != null
                      ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                      : 'Select due date (optional)',
                  style: TextStyle(
                    color: _dueDate != null ? AppConstants.textPrimary : AppConstants.textSecondary,
                    fontSize: 16,
                  ),
                ),
                if (_dueDate != null) ...[
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.clear, color: AppConstants.textSecondary, size: 20),
                    onPressed: () => setState(() => _dueDate = null),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _dueDate = date);
    }
  }

  Widget _buildChecklistInput() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _checklistController,
            decoration: InputDecoration(
              hintText: 'Add a checklist item',
              prefixIcon: const Icon(Icons.add_task_outlined, color: AppConstants.textSecondary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMD),
              ),
            ),
            onSubmitted: (_) => _addChecklistItem(),
          ),
        ),
        const SizedBox(width: AppConstants.spacingSM),
        IconButton(
          onPressed: _addChecklistItem,
          icon: const Icon(Icons.add, color: AppConstants.primaryColor),
          style: IconButton.styleFrom(
            backgroundColor: AppConstants.primaryColor.withOpacity(0.1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusMD)),
          ),
        ),
      ],
    );
  }

  void _addChecklistItem() {
    final text = _checklistController.text.trim();
    if (text.isNotEmpty && !_checklistItems.contains(text)) {
      setState(() {
        _checklistItems.add(text);
        _checklistController.clear();
      });
    }
  }

  Widget _buildChecklistDisplay() {
    return Column(
      children: _checklistItems.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        return Container(
          margin: const EdgeInsets.only(bottom: AppConstants.spacingXS),
          padding: const EdgeInsets.all(AppConstants.spacingSM),
          decoration: BoxDecoration(
            color: AppConstants.backgroundColor,
            borderRadius: BorderRadius.circular(AppConstants.radiusSM),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_box_outline_blank, color: AppConstants.textSecondary, size: 20),
              const SizedBox(width: AppConstants.spacingSM),
              Expanded(
                child: Text(item, style: Theme.of(context).textTheme.bodyMedium),
              ),
              IconButton(
                onPressed: () => setState(() => _checklistItems.removeAt(index)),
                icon: const Icon(Icons.close, size: 18, color: AppConstants.textSecondary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final currentUser = ref.read(currentUserProvider);
      if (currentUser == null) throw Exception('User not logged in');

      final task = Task(
        id: widget.editTask?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        status: widget.editTask?.status ?? TaskStatus.pending,
        priority: _priority,
        assignedToId: widget.assigneeId ??
            (widget.editTask?.assignedToId ??
                (await _getFirstStaffId()) ??
                currentUser.id),
        assignedById: currentUser.id,
        createdAt: widget.editTask?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        dueDate: _dueDate,
        completedAt: widget.editTask?.status == TaskStatus.completed ? widget.editTask?.completedAt : null,
        checklist: _checklistItems,
        completedChecklistItems: widget.editTask?.completedChecklistItems ?? [],
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        estimatedHours: _estimatedHoursController.text.isEmpty ? null : int.tryParse(_estimatedHoursController.text),
      );

      await ref.read(allTasksProvider.notifier).createTask(task);

      if (mounted) {
        // Notify assignee
        if (task.assignedToId != currentUser.id) {
          await ref.read(notificationServiceProvider).notifyTaskAssigned(
            taskId: task.id,
            taskTitle: task.title,
            assigneeId: task.assignedToId,
            assignerName: currentUser.name,
          );
        }
        context.pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save task: $e'), backgroundColor: AppConstants.errorColor),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<String?> _getFirstStaffId() async {
    final staff = await ref.read(staffUsersProvider.future);
    return staff.isNotEmpty ? staff.first.id : null;
  }

  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          PrimaryButton(
            text: 'Delete',
            onPressed: () => Navigator.pop(context, true),
            backgroundColor: AppConstants.errorColor,
          ),
        ],
      ),
    );

    if (confirmed == true && widget.editTask != null) {
      await ref.read(allTasksProvider.notifier).deleteTask(widget.editTask!.id);
      if (mounted) context.pop(true);
    }
  }
}