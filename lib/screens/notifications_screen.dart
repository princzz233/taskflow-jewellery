import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../models/notification.dart';
import '../providers/app_providers.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final notificationsAsync = ref.watch(userNotificationsProvider(currentUser?.id ?? ''));

    if (currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppConstants.primaryColor,
          labelColor: AppConstants.primaryColor,
          unselectedLabelColor: AppConstants.textSecondary,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Unread'),
          ],
        ),
        actions: [
          Consumer(
            builder: (context, ref, _) {
              final unreadCount = ref.watch(userNotificationsProvider(currentUser.id)).when(
                data: (n) => n.where((n) => !n.isRead).length,
                loading: () => 0,
                error: (_, __) => 0,
              );
              return Stack(
                children: [
                  IconButtonWidget(
                    icon: Icons.notifications_none,
                    onPressed: () {},
                    tooltip: 'Notifications',
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppConstants.errorColor,
                          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                        ),
                        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                        child: Text(
                          unreadCount > 99 ? '99+' : unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'mark_all_read',
                child: ListTile(
                  leading: Icon(Icons.done_all, color: AppConstants.successColor),
                  title: Text('Mark All as Read'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'clear_all',
                child: ListTile(
                  leading: Icon(Icons.clear_all, color: AppConstants.errorColor),
                  title: Text('Clear All', style: TextStyle(color: AppConstants.errorColor)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildNotificationList(notificationsAsync, showOnlyUnread: false),
          _buildNotificationList(notificationsAsync, showOnlyUnread: true),
        ],
      ),
    );
  }

  Widget _buildNotificationList(AsyncValue<List<Notification>> notificationsAsync, {required bool showOnlyUnread}) {
    return notificationsAsync.when(
      data: (notifications) {
        final filtered = showOnlyUnread
            ? notifications.where((n) => !n.isRead).toList()
            : notifications;

        if (filtered.isEmpty) {
          return _buildEmptyState(showOnlyUnread);
        }

        // Group by date
        final grouped = _groupByDate(filtered);

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(userNotificationsProvider(ref.read(currentUserProvider)!.id)),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppConstants.spacingMD),
            itemCount: grouped.length,
            itemBuilder: (context, index) {
              final entry = grouped.entries.elementAt(index);
              final dateLabel = entry.key;
              final items = entry.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingSM),
                    child: Text(
                      dateLabel,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppConstants.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ...items.map((notification) => _buildNotificationCard(notification)),
                  const SizedBox(height: AppConstants.spacingMD),
                ],
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppConstants.errorColor),
            const SizedBox(height: AppConstants.spacingMD),
            Text('Failed to load notifications', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppConstants.spacingSM),
            Text(error.toString(), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppConstants.textSecondary)),
          ],
        ),
      ),
    );
  }

  Map<String, List<Notification>> _groupByDate(List<Notification> notifications) {
    final grouped = <String, List<Notification>>{};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (final notification in notifications) {
      final date = DateTime(notification.createdAt.year, notification.createdAt.month, notification.createdAt.day);
      String label;
      if (date == today) {
        label = 'Today';
      } else if (date == yesterday) {
        label = 'Yesterday';
      } else {
        label = '${notification.createdAt.day}/${notification.createdAt.month}/${notification.createdAt.year}';
      }
      grouped.putIfAbsent(label, () => []).add(notification);
    }

    // Sort groups by date (newest first)
    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) {
        final aDate = a.value.first.createdAt;
        final bDate = b.value.first.createdAt;
        return bDate.compareTo(aDate);
      });

    return {for (var e in sortedEntries) e.key: e.value};
  }

  Widget _buildNotificationCard(Notification notification) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppConstants.spacingLG),
        decoration: BoxDecoration(
          color: AppConstants.errorColor,
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Notification'),
            content: const Text('Are you sure you want to delete this notification?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
            ],
          ),
        );
      },
      onDismissed: (_) => ref.read(storageServiceProvider).deleteNotification(notification.id),
      child: Card(
        margin: const EdgeInsets.only(bottom: AppConstants.spacingSM),
        color: notification.isRead ? AppConstants.surfaceColor : AppConstants.primaryColor.withOpacity(0.03),
        child: InkWell(
          onTap: () => _handleNotificationTap(notification),
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacingMD),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon Container
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingSM),
                  decoration: BoxDecoration(
                    color: notification.type.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppConstants.radiusSM),
                  ),
                  child: Icon(
                    notification.type.icon,
                    color: notification.type.color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingMD),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w700,
                              ),
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: AppConstants.primaryColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingXS),
                      Text(
                        notification.message,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppConstants.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppConstants.spacingXS),
                      Row(
                        children: [
                          Text(
                            _formatTime(notification.createdAt),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppConstants.textSecondary,
                            ),
                          ),
                          const SizedBox(width: AppConstants.spacingMD),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppConstants.spacingXS,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: notification.type.color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                            ),
                            child: Text(
                              notification.type.displayName,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: notification.type.color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Action Button
                if (!notification.isRead)
                  IconButton(
                    onPressed: () => ref.read(userNotificationsProvider(ref.read(currentUserProvider)!.id).notifier).markAsRead(notification.id),
                    icon: Icon(Icons.check, color: AppConstants.successColor, size: 20),
                    tooltip: 'Mark as Read',
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool showOnlyUnread) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingXXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppConstants.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusXL),
              ),
              child: Icon(
                showOnlyUnread ? Icons.notifications_none : Icons.notifications_off_outlined,
                size: 50,
                color: AppConstants.primaryColor,
              ),
            ),
            const SizedBox(height: AppConstants.spacingLG),
            Text(
              showOnlyUnread ? 'No Unread Notifications' : 'No Notifications',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppConstants.spacingSM),
            Text(
              showOnlyUnread
                  ? 'You\'re all caught up!'
                  : 'Notifications will appear here when you receive them',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppConstants.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _handleNotificationTap(Notification notification) {
    if (!notification.isRead) {
      ref.read(userNotificationsProvider(ref.read(currentUserProvider)!.id).notifier).markAsRead(notification.id);
    }

    if (notification.action == NotificationAction.viewTask && notification.taskId.isNotEmpty) {
      context.push('/task-detail', extra: {'taskId': notification.taskId});
    }
  }

  void _handleMenuAction(String action) {
    final userId = ref.read(currentUserProvider)!.id;
    switch (action) {
      case 'mark_all_read':
        ref.read(userNotificationsProvider(userId).notifier).markAllAsRead();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All notifications marked as read'), backgroundColor: AppConstants.successColor),
        );
        break;
      case 'clear_all':
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Clear All Notifications'),
            content: const Text('This will delete all notifications. This action cannot be undone.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              TextButton(
                onPressed: () async {
                  final storage = ref.read(storageServiceProvider);
                  final notifications = storage.getUserNotifications(userId);
                  for (final n in notifications) {
                    await storage.deleteNotification(n.id);
                  }
                  ref.invalidate(userNotificationsProvider(userId));
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All notifications cleared'), backgroundColor: AppConstants.successColor),
                  );
                },
                child: const Text('Clear All', style: TextStyle(color: AppConstants.errorColor)),
              ),
            ],
          ),
        );
        break;
    }
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final notificationDate = DateTime(date.year, date.month, date.day);

    if (notificationDate == today) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (notificationDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}