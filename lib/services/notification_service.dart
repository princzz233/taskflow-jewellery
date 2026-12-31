import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/notification.dart';
import '../models/task.dart';
import 'storage_service.dart';
import 'api_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final StorageService _storage = StorageService();
  final ApiService _api = ApiService();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone
    tz.initializeTimeZones();

    // Initialize local notifications
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions
    await _requestPermissions();

    // Initialize Firebase Messaging
    await _initFirebaseMessaging();

    _initialized = true;
  }

  Future<void> _requestPermissions() async {
    // Android 13+ permission
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // iOS permissions
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    // Firebase permissions
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> _initFirebaseMessaging() async {
    // Get FCM token
    final token = await _firebaseMessaging.getToken();
    if (token != null) {
      await _api.registerDeviceToken(token);
    }

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle notification taps when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
  }

  @pragma('vm:entry-point')
  static Future<void> _firebaseMessagingBackgroundHandler(
      RemoteMessage message) async {
    // Handle background messages
    print('Background message: ${message.notification?.title}');
  }

  void _handleForegroundMessage(RemoteMessage message) {
    if (message.notification != null) {
      showNotification(
        id: message.notification.hashCode,
        title: message.notification!.title ?? 'New Notification',
        body: message.notification!.body ?? '',
        payload: message.data.toString(),
      );
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
    // Navigate to relevant screen
    print('Notification tapped: ${message.data}');
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle local notification tap
    print('Local notification tapped: ${response.payload}');
  }

  // Show local notification
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    NotificationDetails? platformDetails,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'task_manager_channel',
      'Task Manager',
      channelDescription: 'Task assignment and completion notifications',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF1E3A8A),
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.active,
    );

    final details = platformDetails ??
        const NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        );

    await _localNotifications.show(id, title, body, details, payload: payload);
  }

  // Task assigned notification
  Future<void> notifyTaskAssigned({
    required String taskId,
    required String taskTitle,
    required String assigneeId,
    required String assignerName,
  }) async {
    await showNotification(
      id: taskId.hashCode,
      title: 'New Task Assigned',
      body: '$assignerName assigned you: $taskTitle',
      payload: 'task:$taskId',
    );

    // Save to local storage
    final notification = Notification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: assigneeId,
      type: NotificationType.taskAssigned,
      title: 'New Task Assigned',
      message: '$assignerName assigned you: $taskTitle',
      taskId: taskId,
      taskTitle: taskTitle,
      senderId: '', // Would be set from current user
      senderName: assignerName,
      createdAt: DateTime.now(),
      isRead: false,
      action: NotificationAction.viewTask,
    );
    await _storage.saveNotification(notification);
  }

  // Task completed notification (for manager)
  Future<void> notifyTaskCompleted({
    required String taskId,
    required String taskTitle,
    required String managerId,
    required String staffName,
  }) async {
    await showNotification(
      id: taskId.hashCode + 1000,
      title: 'Task Completed',
      body: '$staffName completed: $taskTitle',
      payload: 'task:$taskId',
    );

    final notification = Notification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: managerId,
      type: NotificationType.taskCompleted,
      title: 'Task Completed',
      message: '$staffName completed: $taskTitle',
      taskId: taskId,
      taskTitle: taskTitle,
      senderId: '',
      senderName: staffName,
      createdAt: DateTime.now(),
      isRead: false,
      action: NotificationAction.viewTask,
    );
    await _storage.saveNotification(notification);
  }

  // Checklist completed notification
  Future<void> notifyChecklistCompleted({
    required String taskId,
    required String taskTitle,
    required String managerId,
    required String staffName,
  }) async {
    await showNotification(
      id: taskId.hashCode + 2000,
      title: 'Checklist Completed',
      body: '$staffName completed all checklist items for: $taskTitle',
      payload: 'task:$taskId',
    );

    final notification = Notification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: managerId,
      type: NotificationType.checklistCompleted,
      title: 'Checklist Completed',
      message: '$staffName completed all checklist items for: $taskTitle',
      taskId: taskId,
      taskTitle: taskTitle,
      senderId: '',
      senderName: staffName,
      createdAt: DateTime.now(),
      isRead: false,
      action: NotificationAction.viewTask,
    );
    await _storage.saveNotification(notification);
  }

  // Task overdue notification
  Future<void> notifyTaskOverdue({
    required Task task,
    required String userId,
  }) async {
    await showNotification(
      id: task.id.hashCode + 3000,
      title: 'Task Overdue',
      body: 'Task "${task.title}" is past due',
      payload: 'task:${task.id}',
    );

    final notification = Notification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      type: NotificationType.taskOverdue,
      title: 'Task Overdue',
      message: 'Task "${task.title}" is past due',
      taskId: task.id,
      taskTitle: task.title,
      senderId: 'system',
      senderName: 'System',
      createdAt: DateTime.now(),
      isRead: false,
      action: NotificationAction.viewTask,
    );
    await _storage.saveNotification(notification);
  }

  // Task due soon notification
  Future<void> notifyTaskDueSoon({
    required Task task,
    required String userId,
  }) async {
    await showNotification(
      id: task.id.hashCode + 4000,
      title: 'Task Due Soon',
      body: 'Task "${task.title}" is due soon',
      payload: 'task:${task.id}',
    );

    final notification = Notification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      type: NotificationType.taskDueSoon,
      title: 'Task Due Soon',
      message: 'Task "${task.title}" is due soon',
      taskId: task.id,
      taskTitle: task.title,
      senderId: 'system',
      senderName: 'System',
      createdAt: DateTime.now(),
      isRead: false,
      action: NotificationAction.viewTask,
    );
    await _storage.saveNotification(notification);
  }

  // Cancel notification
  Future<void> cancelNotification(int id) async {
    await _localNotifications.cancel(id);
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  // Schedule notification
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'task_manager_scheduled',
      'Scheduled Notifications',
      channelDescription: 'Scheduled task reminders',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}