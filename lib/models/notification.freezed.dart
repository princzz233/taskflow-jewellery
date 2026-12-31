// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

@immutable
abstract class _$Notification implements Notification {
  const _$Notification();

  @override
  String get id;
  @override
  String get userId;
  @override
  NotificationType get type;
  @override
  String get title;
  @override
  String get message;
  @override
  String get taskId;
  @override
  String get taskTitle;
  @override
  String get senderId;
  @override
  String get senderName;
  @override
  DateTime get createdAt;
  @override
  bool get isRead;
  @override
  NotificationAction? get action;
}

class _Notification extends _$Notification {
  _Notification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    required this.taskId,
    required this.taskTitle,
    required this.senderId,
    required this.senderName,
    required this.createdAt,
    required this.isRead,
    this.action,
  });

  @override
  final String id;
  @override
  final String userId;
  @override
  final NotificationType type;
  @override
  final String title;
  @override
  final String message;
  @override
  final String taskId;
  @override
  final String taskTitle;
  @override
  final String senderId;
  @override
  final String senderName;
  @override
  final DateTime createdAt;
  @override
  final bool isRead;
  @override
  final NotificationAction? action;

  @override
  _$NotificationCopyWith<Notification> get copyWith => _$NotificationCopyWith<Notification>(this);

  @override
  Map<String, dynamic> toJson() => _$NotificationToJson(this);

  @override
  String toString() => 'Notification(id: $id, userId: $userId, type: $type, title: $title, message: $message, taskId: $taskId, taskTitle: $taskTitle, senderId: $senderId, senderName: $senderName, createdAt: $createdAt, isRead: $isRead, action: $action)';

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is _Notification &&
            other.id == id &&
            other.userId == userId &&
            other.type == type &&
            other.title == title &&
            other.message == message &&
            other.taskId == taskId &&
            other.taskTitle == taskTitle &&
            other.senderId == senderId &&
            other.senderName == senderName &&
            other.createdAt == createdAt &&
            other.isRead == isRead &&
            other.action == action);
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    type,
    title,
    message,
    taskId,
    taskTitle,
    senderId,
    senderName,
    createdAt,
    isRead,
    action,
  );
}

class _$NotificationCopyWith<$Res> implements $NotificationCopyWith<$Res> {
  _$NotificationCopyWith(this._value);

  final _Notification _value;

  @override
  $Res call({
    String? id,
    String? userId,
    NotificationType? type,
    String? title,
    String? message,
    String? taskId,
    String? taskTitle,
    String? senderId,
    String? senderName,
    DateTime? createdAt,
    bool? isRead,
    NotificationAction? action,
  }) {
    return _Notification(
      id: id ?? _value.id,
      userId: userId ?? _value.userId,
      type: type ?? _value.type,
      title: title ?? _value.title,
      message: message ?? _value.message,
      taskId: taskId ?? _value.taskId,
      taskTitle: taskTitle ?? _value.taskTitle,
      senderId: senderId ?? _value.senderId,
      senderName: senderName ?? _value.senderName,
      createdAt: createdAt ?? _value.createdAt,
      isRead: isRead ?? _value.isRead,
      action: action ?? _value.action,
    ) as $Res;
  }
}

Map<String, dynamic> _$NotificationToJson(_Notification instance) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'type': instance.type.value,
  'title': instance.title,
  'message': instance.message,
  'taskId': instance.taskId,
  'taskTitle': instance.taskTitle,
  'senderId': instance.senderId,
  'senderName': instance.senderName,
  'createdAt': instance.createdAt.toIso8601String(),
  'isRead': instance.isRead,
  'action': instance.action?.value,
};

Notification _$NotificationFromJson(Map<String, dynamic> json) {
  return _Notification(
    id: json['id'] as String,
    userId: json['userId'] as String,
    type: NotificationType.fromJson(json['type']),
    title: json['title'] as String,
    message: json['message'] as String,
    taskId: json['taskId'] as String,
    taskTitle: json['taskTitle'] as String,
    senderId: json['senderId'] as String,
    senderName: json['senderName'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    isRead: json['isRead'] as bool,
    action: json['action'] != null ? NotificationAction.fromJson(json['action']) : null,
  );
}

// NotificationType

class _$NotificationType {
  const _$NotificationType();

  static const NotificationType taskAssigned = NotificationType._('task_assigned');
  static const NotificationType taskCompleted = NotificationType._('task_completed');
  static const NotificationType taskUpdated = NotificationType._('task_updated');
  static const NotificationType checklistCompleted = NotificationType._('checklist_completed');
  static const NotificationType taskOverdue = NotificationType._('task_overdue');
  static const NotificationType taskDueSoon = NotificationType._('task_due_soon');
  static const NotificationType commentAdded = NotificationType._('comment_added');

  static const List<NotificationType> values = <NotificationType>[
    taskAssigned,
    taskCompleted,
    taskUpdated,
    checklistCompleted,
    taskOverdue,
    taskDueSoon,
    commentAdded,
  ];

  static NotificationType fromJson(String value) {
    switch (value) {
      case 'task_assigned':
        return taskAssigned;
      case 'task_completed':
        return taskCompleted;
      case 'task_updated':
        return taskUpdated;
      case 'checklist_completed':
        return checklistCompleted;
      case 'task_overdue':
        return taskOverdue;
      case 'task_due_soon':
        return taskDueSoon;
      case 'comment_added':
        return commentAdded;
      default:
        throw ArgumentError.value(value, 'value', 'Invalid NotificationType value');
    }
  }
}

extension $NotificationTypeExtension on NotificationType {
  String get value {
    switch (this) {
      case NotificationType.taskAssigned:
        return 'task_assigned';
      case NotificationType.taskCompleted:
        return 'task_completed';
      case NotificationType.taskUpdated:
        return 'task_updated';
      case NotificationType.checklistCompleted:
        return 'checklist_completed';
      case NotificationType.taskOverdue:
        return 'task_overdue';
      case NotificationType.taskDueSoon:
        return 'task_due_soon';
      case NotificationType.commentAdded:
        return 'comment_added';
    }
  }
}

// NotificationAction

class _$NotificationAction {
  const _$NotificationAction();

  static const NotificationAction viewTask = NotificationAction._('view_task');
  static const NotificationAction viewDashboard = NotificationAction._('view_dashboard');

  static const List<NotificationAction> values = <NotificationAction>[viewTask, viewDashboard];

  static NotificationAction fromJson(String value) {
    switch (value) {
      case 'view_task':
        return viewTask;
      case 'view_dashboard':
        return viewDashboard;
      default:
        throw ArgumentError.value(value, 'value', 'Invalid NotificationAction value');
    }
  }
}

extension $NotificationActionExtension on NotificationAction {
  String get value {
    switch (this) {
      case NotificationAction.viewTask:
        return 'view_task';
      case NotificationAction.viewDashboard:
        return 'view_dashboard';
    }
  }
}