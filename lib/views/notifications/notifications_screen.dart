import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/models/app_notification.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/services/event_service.dart';
import 'package:ubsi_sport/services/notification_service.dart';
import 'package:ubsi_sport/views/events/event_detail_screen.dart';
import 'package:ubsi_sport/views/history/my_bookings_screen.dart';

class NotificationsScreen extends StatefulWidget {
  final ProfileModel profile;

  const NotificationsScreen({super.key, required this.profile});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _notificationService = NotificationService.instance;
  final _eventService = EventService();
  final _dateFormat = DateFormat('d MMM yyyy', 'id_ID');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pageBg(context),
      appBar: AppBar(
        title: Text(
          'Notifikasi',
          style: TextStyle(
            color: AppTheme.titleText(context),
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: AppTheme.cardSurface(context),
        foregroundColor: AppTheme.titleText(context),
        elevation: 0,
        centerTitle: true,
        actions: [
          AnimatedBuilder(
            animation: _notificationService,
            builder: (context, _) {
              final hasUnread = _notificationService.unreadCount > 0;
              return TextButton(
                onPressed: hasUnread
                    ? () => _notificationService.markAllAsRead()
                    : null,
                child: const Text(
                  'Tandai dibaca',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              );
            },
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _notificationService,
        builder: (context, _) {
          final notifications = _notificationService.notifications;

          return RefreshIndicator(
            onRefresh: _notificationService.sync,
            color: AppTheme.primaryBlue,
            child: notifications.isEmpty
                ? _buildEmptyState()
                : ListView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                    children: [
                      _buildSummaryCard(),
                      const SizedBox(height: 18),
                      for (final notification in notifications)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildNotificationCard(notification),
                        ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard() {
    final unread = _notificationService.unreadCount;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF0B5ED7), Color(0xFF00B4DB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0B5ED7).withOpacity(0.24),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.24)),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pusat Informasi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  unread > 0
                      ? '$unread notifikasi belum dibaca'
                      : 'Semua notifikasi sudah dibaca',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.82),
                  ),
                ),
              ],
            ),
          ),
          if (unread > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.cardSurface(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                unread > 99 ? '99+' : '$unread',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0B5ED7),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(AppNotification notification) {
    final accent = notification.type.color;
    final isUnread = !notification.isRead;

    return Container(
      decoration: BoxDecoration(
        color: isUnread ? const Color(0xFFF8FBFF) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isUnread ? accent.withOpacity(0.24) : const Color(0xFFE9EEF5),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _openNotification(notification),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(notification.type.icon, color: accent, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.titleText(context),
                                height: 1.25,
                              ),
                            ),
                          ),
                          if (isUnread) ...[
                            const SizedBox(width: 8),
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(top: 4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: accent,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification.body,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.45,
                          color: AppTheme.subtleText(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 12,
                            color: AppTheme.textMuted.withOpacity(0.8),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _relativeTime(notification.createdAt),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.subtleText(context),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              notification.type.label,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(32, 90, 32, 40),
      children: [
        Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.cardSurface(context),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0D6EFD).withOpacity(0.10),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 52,
                color: Color(0xFF0D6EFD),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Belum Ada Notifikasi',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.titleText(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Pengingat jadwal, status pembayaran, dan info event baru akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: AppTheme.subtleText(context),
                height: 1.45,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _openNotification(AppNotification notification) async {
    await _notificationService.markAsRead(notification.id);
    if (!mounted) return;

    if (notification.type == AppNotificationType.event &&
        notification.eventId != null) {
      try {
        final event = await _eventService.getEventById(notification.eventId!);
        if (!mounted) return;
        if (event == null) {
          _showMessage('Event ini sudah tidak tersedia.');
          return;
        }
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EventDetailScreen(event: event)),
        );
      } catch (_) {
        if (mounted) _showMessage('Gagal membuka detail event.');
      }
      return;
    }

    if (notification.bookingId != null ||
        notification.type == AppNotificationType.booking ||
        notification.type == AppNotificationType.payment ||
        notification.type == AppNotificationType.reminder) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MyBookingsScreen(profile: widget.profile),
        ),
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF10365C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Text(
            message,
            style: const TextStyle(fontSize: 12.5, color: Colors.white),
          ),
        ),
      );
  }

  String _relativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) return 'Baru saja';
    if (difference.inHours < 1) return '${difference.inMinutes} menit lalu';
    if (difference.inDays < 1) return '${difference.inHours} jam lalu';
    if (difference.inDays == 1) return 'Kemarin';
    if (difference.inDays < 7) return '${difference.inDays} hari lalu';
    return _dateFormat.format(date);
  }
}

extension _NotificationTypeStyle on AppNotificationType {
  IconData get icon {
    switch (this) {
      case AppNotificationType.booking:
        return Icons.confirmation_number_rounded;
      case AppNotificationType.payment:
        return Icons.payments_rounded;
      case AppNotificationType.event:
        return Icons.emoji_events_rounded;
      case AppNotificationType.reminder:
        return Icons.alarm_rounded;
      case AppNotificationType.system:
        return Icons.notifications_rounded;
    }
  }

  Color get color {
    switch (this) {
      case AppNotificationType.booking:
        return const Color(0xFF0D6EFD);
      case AppNotificationType.payment:
        return const Color(0xFF10B981);
      case AppNotificationType.event:
        return const Color(0xFF8B5CF6);
      case AppNotificationType.reminder:
        return const Color(0xFFF59E0B);
      case AppNotificationType.system:
        return AppTheme.textMuted;
    }
  }

  String get label {
    switch (this) {
      case AppNotificationType.booking:
        return 'Pemesanan';
      case AppNotificationType.payment:
        return 'Pembayaran';
      case AppNotificationType.event:
        return 'Event';
      case AppNotificationType.reminder:
        return 'Pengingat';
      case AppNotificationType.system:
        return 'Sistem';
    }
  }
}
