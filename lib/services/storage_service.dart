import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/task.dart';
import '../models/notification.dart';

class StorageService {
  static const String _userBoxName = 'users';
  static const String _taskBoxName = 'tasks';
  static const String _notificationBoxName = 'notifications';
  static const String _settingsBoxName = 'settings';
  static const String _currentUserKey = 'current_user_id';
  static const String _lastSyncKey = 'last_sync_time';

  late Box<User> _userBox;
  late Box<Task> _taskBox;
  late Box<Notification> _notificationBox;
  late Box _settingsBox;
  late SharedPreferences _prefs;

  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  Future<void> initialize() async {
    await Hive.initFlutter();

    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(UserRoleAdapter());
    Hive.registerAdapter(TaskAdapter());
    Hive.registerAdapter(TaskStatusAdapter());
    Hive.registerAdapter(TaskPriorityAdapter());
    Hive.registerAdapter(NotificationAdapter());
    Hive.registerAdapter(NotificationTypeAdapter());
    Hive.registerAdapter(NotificationActionAdapter());

    _userBox = await Hive.openBox<User>(_userBoxName);
    _taskBox = await Hive.openBox<Task>(_taskBoxName);
    _notificationBox = await Hive.openBox<Notification>(_notificationBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);
    _prefs = await SharedPreferences.getInstance();
  }

  // User operations
  Future<void> saveUser(User user) async {
    await _userBox.put(user.id, user);
  }

  User? getUser(String id) => _userBox.get(id);

  List<User> getAllUsers() => _userBox.values.toList();

  List<User> getStaffUsers() => _userBox.values
      .where((u) => u.role == UserRole.staff && u.isActive)
      .toList();

  Future<void> deleteUser(String id) async {
    await _userBox.delete(id);
  }

  // Current user
  Future<void> setCurrentUser(String userId) async {
    await _prefs.setString(_currentUserKey, userId);
  }

  String? getCurrentUserId() => _prefs.getString(_currentUserKey);

  User? getCurrentUser() {
    final id = getCurrentUserId();
    return id != null ? getUser(id) : null;
  }

  Future<void> clearCurrentUser() async {
    await _prefs.remove(_currentUserKey);
  }

  // Task operations
  Future<void> saveTask(Task task) async {
    await _taskBox.put(task.id, task);
  }

  Task? getTask(String id) => _taskBox.get(id);

  List<Task> getAllTasks() => _taskBox.values.toList();

  List<Task> getTasksByAssignee(String userId) => _taskBox.values
      .where((t) => t.assignedToId == userId)
      .toList();

  List<Task> getTasksByAssigner(String userId) => _taskBox.values
      .where((t) => t.assignedById == userId)
      .toList();

  List<Task> getPendingTasks() => _taskBox.values
      .where((t) => t.status == TaskStatus.pending || t.status == TaskStatus.inProgress)
      .toList();

  List<Task> getCompletedTasks() => _taskBox.values
      .where((t) => t.status == TaskStatus.completed)
      .toList();

  List<Task> getOverdueTasks() => _taskBox.values
      .where((t) => t.isOverdue)
      .toList();

  Future<void> deleteTask(String id) async {
    await _taskBox.delete(id);
  }

  // Notification operations
  Future<void> saveNotification(Notification notification) async {
    await _notificationBox.put(notification.id, notification);
  }

  Notification? getNotification(String id) => _notificationBox.get(id);

  List<Notification> getUserNotifications(String userId) => _notificationBox.values
      .where((n) => n.userId == userId)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<Notification> getUnreadNotifications(String userId) => _notificationBox.values
      .where((n) => n.userId == userId && !n.isRead)
      .toList();

  Future<void> markAsRead(String notificationId) async {
    final notification = _notificationBox.get(notificationId);
    if (notification != null) {
      await _notificationBox.put(notificationId, notification.copyWith(isRead: true));
    }
  }

  Future<void> markAllAsRead(String userId) async {
    final notifications = getUserNotifications(userId);
    for (final notification in notifications) {
      if (!notification.isRead) {
        await _notificationBox.put(notification.id, notification.copyWith(isRead: true));
      }
    }
  }

  Future<void> deleteNotification(String id) async {
    await _notificationBox.delete(id);
  }

  // Settings
  Future<void> setLastSync(DateTime time) async {
    await _settingsBox.put(_lastSyncKey, time.millisecondsSinceEpoch);
  }

  DateTime? getLastSync() {
    final ms = _settingsBox.get(_lastSyncKey);
    return ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  Future<void> setSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  T? getSetting<T>(String key) => _settingsBox.get(key);

  // Clear all data (for logout)
  Future<void> clearAll() async {
    await _userBox.clear();
    await _taskBox.clear();
    await _notificationBox.clear();
    await clearCurrentUser();
  }
}