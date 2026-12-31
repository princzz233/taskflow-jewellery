import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/task.dart';
import '../models/notification.dart';
import 'storage_service.dart';

class ApiService {
  static const String _baseUrl = 'https://api.taskmanager.example.com/v1';
  static const String _apiKeyKey = 'api_key';
  static const String _deviceTokenKey = 'device_token';

  final StorageService _storage = StorageService();
  final SharedPreferences _prefs;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal() : _prefs = SharedPreferences.getInstance() as SharedPreferences;

  String? get _apiKey => _prefs.getString(_apiKeyKey);
  String? get _deviceToken => _prefs.getString(_deviceTokenKey);

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_apiKey != null) 'Authorization': 'Bearer $_apiKey',
  };

  // Auth
  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: _headers,
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _prefs.setString(_apiKeyKey, data['token']);
        await _syncUserData();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    await _prefs.remove(_apiKeyKey);
    await _storage.clearAll();
  }

  // User sync
  Future<void> _syncUserData() async {
    final users = await fetchUsers();
    for (final user in users) {
      await _storage.saveUser(user);
    }
  }

  Future<List<User>> fetchUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/users'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => User.fromJson(json)).toList();
      }
    } catch (e) {
      // Return local data on error
    }
    return _storage.getAllUsers();
  }

  // Task operations
  Future<Task?> createTask(Task task) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/tasks'),
        headers: _headers,
        body: jsonEncode(task.toJson()),
      );
      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final createdTask = Task.fromJson(data);
        await _storage.saveTask(createdTask);
        return createdTask;
      }
    } catch (e) {
      // Save locally if offline
      await _storage.saveTask(task);
    }
    return task;
  }

  Future<Task?> updateTask(Task task) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/tasks/${task.id}'),
        headers: _headers,
        body: jsonEncode(task.toJson()),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final updatedTask = Task.fromJson(data);
        await _storage.saveTask(updatedTask);
        return updatedTask;
      }
    } catch (e) {
      await _storage.saveTask(task);
    }
    return task;
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await http.delete(
        Uri.parse('$_baseUrl/tasks/$taskId'),
        headers: _headers,
      );
    } catch (e) {
      // Ignore network errors
    }
    await _storage.deleteTask(taskId);
  }

  Future<List<Task>> fetchTasks() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/tasks'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final tasks = data.map((json) => Task.fromJson(json)).toList();
        for (final task in tasks) {
          await _storage.saveTask(task);
        }
        return tasks;
      }
    } catch (e) {
      // Return local data
    }
    return _storage.getAllTasks();
  }

  // Notifications
  Future<void> registerDeviceToken(String token) async {
    await _prefs.setString(_deviceTokenKey, token);
    try {
      await http.post(
        Uri.parse('$_baseUrl/notifications/register-device'),
        headers: _headers,
        body: jsonEncode({'token': token, 'platform': 'flutter'}),
      );
    } catch (e) {
      // Ignore
    }
  }

  Future<List<Notification>> fetchNotifications() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/notifications'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final notifications = data.map((json) => Notification.fromJson(json)).toList();
        for (final notification in notifications) {
          await _storage.saveNotification(notification);
        }
        return notifications;
      }
    } catch (e) {
      // Return local
    }
    return [];
  }

  Future<void> markNotificationRead(String notificationId) async {
    try {
      await http.patch(
        Uri.parse('$_baseUrl/notifications/$notificationId/read'),
        headers: _headers,
      );
    } catch (e) {
      // Ignore
    }
    await _storage.markAsRead(notificationId);
  }

  // Sync
  Future<void> fullSync() async {
    await Future.wait([
      fetchUsers(),
      fetchTasks(),
      fetchNotifications(),
    ]);
    await _storage.setLastSync(DateTime.now());
  }

  bool get isLoggedIn => _apiKey != null;
}