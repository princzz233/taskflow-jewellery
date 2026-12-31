// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

@immutable
abstract class _$Task implements Task {
  const _$Task();

  @override
  String get id;
  @override
  String get title;
  @override
  String get description;
  @override
  TaskStatus get status;
  @override
  TaskPriority get priority;
  @override
  String get assignedToId;
  @override
  String get assignedById;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  DateTime? get dueDate;
  @override
  DateTime? get completedAt;
  @override
  List<String> get checklist;
  @override
  List<String> get completedChecklistItems;
  @override
  String? get notes;
  @override
  List<String>? get attachments;
  @override
  int? get estimatedHours;
  @override
  int? get actualHours;
}

class _Task extends _$Task {
  _Task({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.assignedToId,
    required this.assignedById,
    required this.createdAt,
    required this.updateedAt,
    this.dueDate,
    this.completedAt,
    required this.checklist,
    required this.completedChecklistItems,
    this.notes,
    this.attachments,
    this.estimatedHours,
    this.actualHours,
  });

  @override
  final String id;
  @override
  final String title;
  @override
  final String description;
  @override
  final TaskStatus status;
  @override
  final TaskPriority priority;
  @override
  final String assignedToId;
  @override
  final String assignedById;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? dueDate;
  @override
  final DateTime? completedAt;
  @override
  final List<String> checklist;
  @override
  final List<String> completedChecklistItems;
  @override
  final String? notes;
  @override
  final List<String>? attachments;
  @override
  final int? estimatedHours;
  @override
  final int? actualHours;

  @override
  _$TaskCopyWith<Task> get copyWith => _$TaskCopyWith<Task>(this);

  @override
  Map<String, dynamic> toJson() => _$TaskToJson(this);

  @override
  String toString() => 'Task(id: $id, title: $title, description: $description, status: $status, priority: $priority, assignedToId: $assignedToId, assignedById: $assignedById, createdAt: $createdAt, updatedAt: $updatedAt, dueDate: $dueDate, completedAt: $completedAt, checklist: $checklist, completedChecklistItems: $completedChecklistItems, notes: $notes, attachments: $attachments, estimatedHours: $estimatedHours, actualHours: $actualHours)';

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is _Task &&
            other.id == id &&
            other.title == title &&
            other.description == description &&
            other.status == status &&
            other.priority == priority &&
            other.assignedToId == assignedToId &&
            other.assignedById == assignedById &&
            other.createdAt == createdAt &&
            other.updatedAt == updatedAt &&
            other.dueDate == dueDate &&
            other.completedAt == completedAt &&
            other.checklist == checklist &&
            other.completedChecklistItems == completedChecklistItems &&
            other.notes == notes &&
            other.attachments == attachments &&
            other.estimatedHours == estimatedHours &&
            other.actualHours == actualHours);
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    status,
    priority,
    assignedToId,
    assignedById,
    createdAt,
    updatedAt,
    dueDate,
    completedAt,
    checklist,
    completedChecklistItems,
    notes,
    attachments,
    estimatedHours,
    actualHours,
  );
}

class _$TaskCopyWith<$Res> implements $TaskCopyWith<$Res> {
  _$TaskCopyWith(this._value);

  final _Task _value;

  @override
  $Res call({
    String? id,
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    String? assignedToId,
    String? assignedById,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? dueDate,
    DateTime? completedAt,
    List<String>? checklist,
    List<String>? completedChecklistItems,
    String? notes,
    List<String>? attachments,
    int? estimatedHours,
    int? actualHours,
  }) {
    return _Task(
      id: id ?? _value.id,
      title: title ?? _value.title,
      description: description ?? _value.description,
      status: status ?? _value.status,
      priority: priority ?? _value.priority,
      assignedToId: assignedToId ?? _value.assignedToId,
      assignedById: assignedById ?? _value.assignedById,
      createdAt: createdAt ?? _value.createdAt,
      updatedAt: updatedAt ?? _value.updatedAt,
      dueDate: dueDate ?? _value.dueDate,
      completedAt: completedAt ?? _value.completedAt,
      checklist: checklist ?? _value.checklist,
      completedChecklistItems: completedChecklistItems ?? _value.completedChecklistItems,
      notes: notes ?? _value.notes,
      attachments: attachments ?? _value.attachments,
      estimatedHours: estimatedHours ?? _value.estimatedHours,
      actualHours: actualHours ?? _value.actualHours,
    ) as $Res;
  }
}

Map<String, dynamic> _$TaskToJson(_Task instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'status': instance.status.value,
  'priority': instance.priority.value,
  'assignedToId': instance.assignedToId,
  'assignedById': instance.assignedById,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'dueDate': instance.dueDate?.toIso8601String(),
  'completedAt': instance.completedAt?.toIso8601String(),
  'checklist': instance.checklist,
  'completedChecklistItems': instance.completedChecklistItems,
  'notes': instance.notes,
  'attachments': instance.attachments,
  'estimatedHours': instance.estimatedHours,
  'actualHours': instance.actualHours,
};

Task _$TaskFromJson(Map<String, dynamic> json) {
  return _Task(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    status: TaskStatus.fromJson(json['status']),
    priority: TaskPriority.fromJson(json['priority']),
    assignedToId: json['assignedToId'] as String,
    assignedById: json['assignedById'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : null,
    completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt'] as String) : null,
    checklist: (json['checklist'] as List<dynamic>).cast<String>(),
    completedChecklistItems: (json['completedChecklistItems'] as List<dynamic>).cast<String>(),
    notes: json['notes'] as String?,
    attachments: (json['attachments'] as List<dynamic>?)?.cast<String>(),
    estimatedHours: json['estimatedHours'] as int?,
    actualHours: json['actualHours'] as int?,
  );
}

// TaskStatus

class _$TaskStatus {
  const _$TaskStatus();

  static const TaskStatus pending = TaskStatus._('pending');
  static const TaskStatus inProgress = TaskStatus._('in_progress');
  static const TaskStatus completed = TaskStatus._('completed');
  static const TaskStatus cancelled = TaskStatus._('cancelled');
  static const TaskStatus onHold = TaskStatus._('on_hold');

  static const List<TaskStatus> values = <TaskStatus>[pending, inProgress, completed, cancelled, onHold];

  static TaskStatus fromJson(String value) {
    switch (value) {
      case 'pending':
        return pending;
      case 'in_progress':
        return inProgress;
      case 'completed':
        return completed;
      case 'cancelled':
        return cancelled;
      case 'on_hold':
        return onHold;
      default:
        throw ArgumentError.value(value, 'value', 'Invalid TaskStatus value');
    }
  }
}

extension $TaskStatusExtension on TaskStatus {
  String get value {
    switch (this) {
      case TaskStatus.pending:
        return 'pending';
      case TaskStatus.inProgress:
        return 'in_progress';
      case TaskStatus.completed:
        return 'completed';
      case TaskStatus.cancelled:
        return 'cancelled';
      case TaskStatus.onHold:
        return 'on_hold';
    }
  }
}

// TaskPriority

class _$TaskPriority {
  const _$TaskPriority();

  static const TaskPriority low = TaskPriority._('low');
  static const TaskPriority medium = TaskPriority._('medium');
  static const TaskPriority high = TaskPriority._('high');
  static const TaskPriority urgent = TaskPriority._('urgent');

  static const List<TaskPriority> values = <TaskPriority>[low, medium, high, urgent];

  static TaskPriority fromJson(String value) {
    switch (value) {
      case 'low':
        return low;
      case 'medium':
        return medium;
      case 'high':
        return high;
      case 'urgent':
        return urgent;
      default:
        throw ArgumentError.value(value, 'value', 'Invalid TaskPriority value');
    }
  }
}

extension $TaskPriorityExtension on TaskPriority {
  String get value {
    switch (this) {
      case TaskPriority.low:
        return 'low';
      case TaskPriority.medium:
        return 'medium';
      case TaskPriority.high:
        return 'high';
      case TaskPriority.urgent:
        return 'urgent';
    }
  }
}