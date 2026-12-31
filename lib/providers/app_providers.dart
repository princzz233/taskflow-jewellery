import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../models/task.dart';
import '../models/notification.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

// Core service providers
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

// Auth state
final currentUserProvider = StateNotifierProvider<CurrentUserNotifier, User?>((ref) {
  return CurrentUserNotifier(ref.read(storageServiceProvider));
});

class CurrentUserNotifier extends StateNotifier<User?> {
  final StorageService _storage;

  CurrentUserNotifier(this._storage) : super(null) {
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    state = _storage.getCurrentUser();
  }

  Future<void> setCurrentUser(User user) async {
    await _storage.setCurrentUser(user.id);
    state = user;
  }

  Future<void> clearCurrentUser() async {
    await _storage.clearCurrentUser();
    state = null;
  }

  bool get isManager => state?.role == UserRole.manager || state?.role == UserRole.admin;
  bool get isStaff => state?.role == UserRole.staff;
}

// Users providers
final allUsersProvider = FutureProvider<List<User>>((ref) async {
  final storage = ref.read(storageServiceProvider);
  return storage.getAllUsers();
});

final staffUsersProvider = FutureProvider<List<User>>((ref) async {
  final storage = ref.read(storageServiceProvider);
  return storage.getStaffUsers();
});

// Tasks providers
final allTasksProvider = StateNotifierProvider<TasksNotifier, AsyncValue<List<Task>>>((ref) {
  return TasksNotifier(ref.read(storageServiceProvider), ref.read(apiServiceProvider));
});

class TasksNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  final StorageService _storage;
  final ApiService _api;

  TasksNotifier(this._storage, this._api) : super(const AsyncValue.loading()) {
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    state = const AsyncValue.loading();
    try {
      final tasks = _storage.getAllTasks();
      state = AsyncValue.data(tasks);
      // Try to sync from API
      _syncFromApi();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> _syncFromApi() async {
    try {
      final tasks = await _api.fetchTasks();
      if (mounted) {
        state = AsyncValue.data(tasks);
      }
    } catch (e) {
      // Ignore sync errors, keep local data
    }
  }

  Future<Task?> createTask(Task task) async {
    final currentState = state;
    if (currentState is AsyncData) {
      final newTasks = [...currentState.value, task];
      state = AsyncValue.data(newTasks);
    }
    return await _api.createTask(task);
  }

  Future<Task?> updateTask(Task task) async {
    final currentState = state;
    if (currentState is AsyncData) {
      final newTasks = currentState.value.map((t) => t.id == task.id ? task : t).toList();
      state = AsyncValue.data(newTasks);
    }
    return await _api.updateTask(task);
  }

  Future<void> deleteTask(String taskId) async {
    final currentState = state;
    if (currentState is AsyncData) {
      final newTasks = currentState.value.where((t) => t.id != taskId).toList();
      state = AsyncValue.data(newTasks);
    }
    await _api.deleteTask(taskId);
  }

  List<Task> getTasksByAssignee(String userId) {
    final currentState = state;
    if (currentState is AsyncData) {
      return currentState.value.where((t) => t.assignedToId == userId).toList();
    }
    return [];
  }

  List<Task> getTasksByAssigner(String userId) {
    final currentState = state;
    if (currentState is AsyncData) {
      return currentState.value.where((t) => t.assignedById == userId).toList();
    }
    return [];
  }

  List<Task> getPendingTasks() {
    final currentState = state;
    if (currentState is AsyncData) {
      return currentState.value
          .where((t) => t.status == TaskStatus.pending || t.status == TaskStatus.inProgress)
          .toList();
    }
    return [];
  }

  List<Task> getCompletedTasks() {
    final currentState = state;
    if (currentState is AsyncData) {
      return currentState.value.where((t) => t.status == TaskStatus.completed).toList();
    }
    return [];
  }

  List<Task> getOverdueTasks() {
    final currentState = state;
    if (currentState is AsyncData) {
      return currentState.value.where((t) => t.isOverdue).toList();
    }
    return [];
  }
}

// User-specific tasks
final userTasksProvider = Provider.family<List<Task>, String>((ref, userId) {
  final tasksAsync = ref.watch(allTasksProvider);
  return tasksAsync.when(
    data: (tasks) => tasks.where((t) => t.assignedToId == userId).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

final managerTasksProvider = Provider.family<List<Task>, String>((ref, managerId) {
  final tasksAsync = ref.watch(allTasksProvider);
  return tasksAsync.when(
    data: (tasks) => tasks.where((t) => t.assignedById == managerId).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Notifications providers
final userNotificationsProvider = StateNotifierProvider.family<NotificationsNotifier, AsyncValue<List<Notification>>, String>((ref, userId) {
  return NotificationsNotifier(ref.read(storageServiceProvider), userId);
});

class NotificationsNotifier extends StateNotifier<AsyncValue<List<Notification>>> {
  final StorageService _storage;
  final String _userId;

  NotificationsNotifier(this._storage, this._userId) : super(const AsyncValue.loading()) {
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    state = const AsyncValue.loading();
    try {
      final notifications = _storage.getUserNotifications(_userId);
      state = AsyncValue.data(notifications);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> markAsRead(String notificationId) async {
    await _storage.markAsRead(notificationId);
    final currentState = state;
    if (currentState is AsyncData) {
      final updated = currentState.value.map((n) {
        if (n.id == notificationId) {
          return n.copyWith(isRead: true);
        }
        return n;
      }).toList();
      state = AsyncValue.data(updated);
    }
  }

  Future<void> markAllAsRead() async {
    await _storage.markAllAsRead(_userId);
    final currentState = state;
    if (currentState is AsyncData) {
      final updated = currentState.value.map((n) => n.copyWith(isRead: true)).toList();
      state = AsyncValue.data(updated);
    }
  }

  int get unreadCount {
    final currentState = state;
    if (currentState is AsyncData) {
      return currentState.value.where((n) => !n.isRead).length;
    }
    return 0;
  }
}

// Task statistics for dashboard
final taskStatsProvider = Provider.family<TaskStats, String>((ref, userId) {
  final tasksAsync = ref.watch(allTasksProvider);
  return tasksAsync.when(
    data: (tasks) {
      final userTasks = tasks.where((t) => t.assignedToId == userId).toList();
      return TaskStats.fromTasks(userTasks);
    },
    loading: () => TaskStats.empty(),
    error: (_, __) => TaskStats.empty(),
  );
});

final managerTaskStatsProvider = Provider.family<ManagerTaskStats, String>((ref, managerId) {
  final tasksAsync = ref.watch(allTasksProvider);
  return tasksAsync.when(
    data: (tasks) {
      final managerTasks = tasks.where((t) => t.assignedById == managerId).toList();
      return ManagerTaskStats.fromTasks(managerTasks);
    },
    loading: () => ManagerTaskStats.empty(),
    error: (_, __) => ManagerTaskStats.empty(),
  );
});

class TaskStats {
  final int total;
  final int pending;
  final int inProgress;
  final int completed;
  final int overdue;
  final int dueSoon;

  const TaskStats({
    required this.total,
    required this.pending,
    required this.inProgress,
    required this.completed,
    required this.overdue,
    required this.dueSoon,
  });

  factory TaskStats.fromTasks(List<Task> tasks) {
    final now = DateTime.now();
    final soon = now.add(const Duration(days: 3));
    return TaskStats(
      total: tasks.length,
      pending: tasks.where((t) => t.status == TaskStatus.pending).length,
      inProgress: tasks.where((t) => t.status == TaskStatus.inProgress).length,
      completed: tasks.where((t) => t.status == TaskStatus.completed).length,
      overdue: tasks.where((t) => t.isOverdue).length,
      dueSoon: tasks.where((t) {
        if (t.dueDate == null) return false;
        return t.dueDate!.isAfter(now) && t.dueDate!.isBefore(soon) && t.status != TaskStatus.completed;
      }).length,
    );
  }

  factory TaskStats.empty() => const TaskStats(
    total: 0,
    pending: 0,
    inProgress: 0,
    completed: 0,
    overdue: 0,
    dueSoon: 0,
  );
}

class ManagerTaskStats {
  final int totalAssigned;
  final int pending;
  final int inProgress;
  final int completed;
  final int overdue;
  final Map<String, int> byStaff;
  final Map<TaskStatus, int> byStatus;

  const ManagerTaskStats({
    required this.totalAssigned,
    required this.pending,
    required this.inProgress,
    required this.completed,
    required this.overdue,
    required this.byStaff,
    required this.byStatus,
  });

  factory ManagerTaskStats.fromTasks(List<Task> tasks) {
    final byStaff = <String, int>{};
    final byStatus = <TaskStatus, int>{};

    for (final task in tasks) {
      byStaff[task.assignedToId] = (byStaff[task.assignedToId] ?? 0) + 1;
      byStatus[task.status] = (byStatus[task.status] ?? 0) + 1;
    }

    return ManagerTaskStats(
      totalAssigned: tasks.length,
      pending: tasks.where((t) => t.status == TaskStatus.pending).length,
      inProgress: tasks.where((t) => t.status == TaskStatus.inProgress).length,
      completed: tasks.where((t) => t.status == TaskStatus.completed).length,
      overdue: tasks.where((t) => t.isOverdue).length,
      byStaff: byStaff,
      byStatus: byStatus,
    );
  }

  factory ManagerTaskStats.empty() => const ManagerTaskStats(
    totalAssigned: 0,
    pending: 0,
    inProgress: 0,
    completed: 0,
    overdue: 0,
    byStaff: {},
    byStatus: {},
  );
}