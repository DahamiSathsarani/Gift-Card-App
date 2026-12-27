import 'dart:convert';
import 'package:http/http.dart' as http;
import '../base_url.dart';

class NotificationService {

  Future<List<dynamic>?> getNotifications(String userMobile) async {
    final String url = '${BaseUrl.notificationBaseUrl}/notifications/get/$userMobile';

    final response = await http.get(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      print('Failed to load cart notifications: ${response.statusCode}');
      return null;
    }
  }

  Future<void> markAsRead(int id) async {
    final String url = '${BaseUrl.notificationBaseUrl}/notifications/markAsRead/$id';

    final response = await http.put(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode != 200) {
      print('Failed to mark as read: ${response.statusCode}');
    }
  }

}
