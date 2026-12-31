import 'package:freezed_annotation/freezed_annotation.dart';
import 'task.dart';

part 'notification.freezed.dart';
part 'notification.g.dart';

@freezed
class Notification with _$Notification {
  const factory Notification({
    required String id,
    required String userId,
    required NotificationType type,
    required String title,
    required String message,
    required String taskId,
    required String taskTitle,
    required String senderId,
    required String senderName,
    required DateTime createdAt,
    required bool isRead,
    NotificationAction? action,
  }) = _Notification;

  factory Notification.fromJson(Map<String, dynamic> json) => _$NotificationFromJson(json);
}

enum NotificationType {
  @JsonValue('task_assigned')
  taskAssigned,
  @JsonValue('task_completed')
  taskCompleted,
  @JsonValue('task_updated')
  taskUpdated,
  @JsonValue('checklist_completed')
  checklistCompleted,
  @JsonValue('task_overdue')
  taskOverdue,
  @JsonValue('task_due_soon')
  taskDueSoon,
  @JsonValue('comment_added')
  commentAdded,
}

enum NotificationAction {
  @JsonValue('view_task')
  viewTask,
  @JsonValue('view_dashboard')
  viewDashboard,
}

extension NotificationTypeExtension on NotificationType {
  String get displayName {
    switch (this) {
      case NotificationType.taskAssigned:
        return 'Task Assigned';
      case NotificationType.taskCompleted:
        return 'Task Completed';
      case NotificationType.taskUpdated:
        return 'Task Updated';
      case NotificationType.checklistCompleted:
        return 'Checklist Completed';
      case NotificationType.taskOverdue:
        return 'Task Overdue';
      case NotificationType.taskDueSoon:
        return 'Task Due Soon';
      case NotificationType.commentAdded:
        return 'Comment Added';
    }
  }

  IconData get icon {
    switch (this) {
      case NotificationType.taskAssigned:
        return Icons.assignment_turned_in;
      case NotificationType.taskCompleted:
        return Icons.check_circle;
      case NotificationType.taskUpdated:
        return Icons.update;
      case NotificationType.checklistCompleted:
        return Icons.checklist;
      case NotificationType.taskOverdue:
        return Icons.warning;
      case NotificationType.taskDueSoon:
        return Icons.schedule;
      case NotificationType.commentAdded:
        return Icons.comment;
    }
  }

  Color get color {
    switch (this) {
      case NotificationType.taskAssigned:
        return const Color(0xFF3B82F6);
      case NotificationType.taskCompleted:
        return const Color(0xFF10B981);
      case NotificationType.taskUpdated:
        return const Color(0xFFF59E0B);
      case NotificationType.checklistCompleted:
        return const Color(0xFF8B5CF6);
      case NotificationType.taskOverdue:
        return const Color(0xFFEF4444);
      case NotificationType.taskDueSoon:
        return const Color(0xFF06B6D4);
      case NotificationType.commentAdded:
        return const Color(0xFFEC4899);
    }
  }
}