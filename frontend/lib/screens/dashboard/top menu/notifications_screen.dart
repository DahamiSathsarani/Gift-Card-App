import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/services/notification_API/notification_service.dart';
import 'package:frontend/theme/app_gradients.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _storage = const FlutterSecureStorage();

  List<dynamic> newNotifications = [];
  List<dynamic> oldNotifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    final mobile = await _storage.read(key: 'phone');
    if (mobile == null) return;

    final response = await NotificationService().getNotifications(mobile);

    if (response != null) {
      response.sort((a, b) => DateTime.parse(b['createdAt'])
          .compareTo(DateTime.parse(a['createdAt'])));

      setState(() {
        newNotifications = response.where((n) => n['isRead'] == false).toList();
        oldNotifications = response.where((n) => n['isRead'] == true).toList();
        isLoading = false;
      });
    }
  }

  Future<void> _onNotificationTap(dynamic notification) async {
    await NotificationService().markAsRead(notification['id']);
    _fetchNotifications(); 
  }

  Widget _buildNotificationCard(dynamic data, {bool isNew = false}) {
    final DateTime createdAt = DateTime.parse(data['createdAt']);
    final String timeStr = isNew
        ? DateFormat('hh:mma').format(createdAt)
        : DateFormat('yyyy.MM.dd').format(createdAt);

    if (isNew) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          gradient: AppGradients.secondaryGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          margin: const EdgeInsets.all(1.5),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.grayColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: _notificationContent(data, timeStr),
        ),
      );
    } else {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.grayColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: _notificationContent(data, timeStr),
      );
    }
  }

  Widget _notificationContent(dynamic data, String timeStr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                data['title'] ?? '',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            Text(
              timeStr,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          data['message'] ?? '',
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  if (newNotifications.isNotEmpty) ...[
                    const Text(
                      'New',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...newNotifications.map((n) => GestureDetector(
                      onTap: () => _onNotificationTap(n),
                      child: _buildNotificationCard(n, isNew: true),
                    )),
                    const SizedBox(height: 24),
                  ],
                  if (oldNotifications.isNotEmpty) ...[
                    const Text(
                      'Earlier',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...oldNotifications.map((n) => _buildNotificationCard(n)),
                  ],
                ],
              ),
            ),
    );
  }
}
