import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/models/notification_model.dart';
import 'package:mykywa_mobile/repositories/notification_repository.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationRepository _repository = NotificationRepository();

  @override
  void initState() {
    super.initState();
    // Ensure Spanish locale for timeago
    timeago.setLocaleMessages('es', timeago.EsMessages());
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Notificaciones',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () => _repository.markAllAsRead(),
            child: Text(
              'Marcar leídas',
              style: GoogleFonts.inter(
                color: MykywaColors.primaryYellow,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<List<NotificationModel>>(
        stream: _repository.getUserNotifications(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: MykywaColors.primaryYellow));
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error cargando notificaciones',
                style: GoogleFonts.inter(color: MykywaColors.greyText),
              ),
            );
          }

          final notifications = snapshot.data ?? [];

          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.notifications_off_outlined, size: 60, color: Colors.grey.shade400),
                   const SizedBox(height: 16),
                   Text(
                     'No tienes notificaciones',
                     style: GoogleFonts.poppins(
                       color: MykywaColors.greyText,
                       fontSize: 16,
                       fontWeight: FontWeight.w500,
                     ),
                   ),
                ],
              ),
            );
          }

          return ListView.separated(
            itemCount: notifications.length,
            separatorBuilder: (context, index) => Divider(
              height: 1, 
              color: Colors.grey.shade200,
              indent: 72, 
            ),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return _NotificationTile(
                notification: notification,
                onTap: () {
                  if (!notification.isRead) {
                    _repository.markAsRead(notification.id);
                  }
                  // Action handling would go here (e.g., navigate to booking details)
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool isUnread = !notification.isRead;

    // Determine icon and color based on type
    IconData iconData;
    Color iconColor;
    Color bgColor;

    switch (notification.type) {
      case NotificationType.booking:
        iconData = Icons.calendar_today;
        iconColor = Colors.blue;
        bgColor = Colors.blue.shade50;
        break;
      case NotificationType.message:
        iconData = Icons.chat_bubble_outline;
        iconColor = Colors.green;
        bgColor = Colors.green.shade50;
        break;
      case NotificationType.alert:
        iconData = Icons.warning_amber_rounded;
        iconColor = Colors.orange;
        bgColor = Colors.orange.shade50;
        break;
      case NotificationType.system:
      default:
        iconData = Icons.info_outline;
        iconColor = MykywaColors.primaryYellow;
        bgColor = MykywaColors.lightYellow;
        break;
    }

    return Material(
      color: isUnread ? Colors.blue.withValues(alpha: 0.03) : Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Unread Indicator Dot
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 20, right: 8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isUnread ? Colors.blue : Colors.transparent,
                ),
              ),

              // Icon Avatar
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(iconData, color: iconColor, size: 22),
                ),
              ),

              const SizedBox(width: 16),

              // Text Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: GoogleFonts.poppins(
                              fontWeight: isUnread ? FontWeight.w600 : FontWeight.w500,
                              fontSize: 15,
                              color: isUnread ? MykywaColors.darkText : Colors.grey.shade800,
                            ),
                          ),
                        ),
                        Text(
                          timeago.format(notification.timestamp, locale: 'es'),
                          style: GoogleFonts.inter(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      style: GoogleFonts.inter(
                        color: isUnread ? Colors.grey.shade800 : Colors.grey.shade600,
                        fontSize: 14,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
