import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/shared/custom_widgets.dart';
import '../../../../core/shared/glass_card.dart';
import '../../../../core/shared/providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(context, ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final notifications = ref.watch(notificationListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('System Alerts'),
        actions: [
          if (notifications.isNotEmpty) ...[
            TextButton(
              onPressed: () {
                for (final n in notifications) {
                  if (!n.isRead) {
                    ref.read(notificationListProvider.notifier).markAsRead(n.id);
                  }
                }
              },
              child: const Text('Mark all read', style: TextStyle(fontSize: 12)),
            ),
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
              onPressed: () {
                ref.read(notificationListProvider.notifier).clearAll();
              },
            ),
          ]
        ],
      ),
      body: notifications.isEmpty
          ? const EmptyStateWidget(
              title: 'All Caught Up!',
              message: 'No pending alerts or material notifications.',
              icon: Icons.notifications_off_outlined,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
              itemCount: notifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final notif = notifications[idx];
                final time = DateTime.tryParse(notif.time) ?? DateTime.now();

                return GestureDetector(
                  onTap: () {
                    if (!notif.isRead) {
                      ref.read(notificationListProvider.notifier).markAsRead(notif.id);
                    }
                  },
                  child: GlassCard(
                    padding: const EdgeInsets.all(12),
                    bordercolor: notif.isRead 
                        ? null 
                        : theme.primaryColor.withOpacity(0.3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon type indicator
                        _getNotifIconBox(notif.type),
                        const SizedBox(width: 12),
                        // Text messages
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      notif.title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: notif.isRead ? FontWeight.bold : FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  if (!notif.isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(color: theme.primaryColor, shape: BoxShape.circle),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                notif.message,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                DateFormat('MMM d, j:mm a').format(time),
                                style: TextStyle(fontSize: 9, color: Colors.blueAccent.shade200, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _getNotifIconBox(String type) {
    IconData icon;
    Color color;
    switch (type) {
      case 'warning':
        icon = Icons.warning_amber_rounded;
        color = Colors.orange;
        break;
      case 'success':
        icon = Icons.check_circle_outline_rounded;
        color = Colors.green;
        break;
      case 'info':
      default:
        icon = Icons.info_outline;
        color = Colors.blue;
        break;
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
      child: Icon(icon, size: 18, color: color),
    );
  }
}
