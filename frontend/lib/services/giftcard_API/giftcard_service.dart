import 'dart:convert';
import 'package:http/http.dart' as http;
import '../base_url.dart';

class GiftcardService {
  Future<Map<String, dynamic>?> createGiftcard(String senderMobile, String field, dynamic value) async {
    final String url = '${BaseUrl.giftcardBaseUrl}/giftcards/create';

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'sender_mobile': senderMobile,
        'field': field,
        'value': value,
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      return null;
    }
  }

  Future<bool> updateGiftcardField({
    required int giftcardId,
    required String field,
    required dynamic value,
  }) async {
    final String url = '${BaseUrl.giftcardBaseUrl}/giftcards/$giftcardId/update';

    try {
      final response = await http.patch(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'field': field, 'value': value}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating giftcard: $e');
      return false;
    }
  }

  Future<http.Response> getGiftcardCategories() async {
    final String url = '${BaseUrl.giftcardBaseUrl}/giftcard-categories/get';

    return await http.get(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
    );
  }

  Future<bool> addToCartGiftcard({
    required int id,
    required int amount,
    required int categoryDesignId,
    String? message,
  }) async {
    final String url = '${BaseUrl.giftcardBaseUrl}/giftcards/$id/add-to-cart';

    final response = await http.patch(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'amount': amount,
        'category_design_id': categoryDesignId,
        if (message != null && message.isNotEmpty) 'message': message,
      }),
    );

    return response.statusCode == 200;
  }

  Future<List<dynamic>?> getCartGiftcards(String senderMobile) async {
    final String url = '${BaseUrl.giftcardBaseUrl}/giftcards/get-cart/$senderMobile';

    final response = await http.get(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(response.body);
      return json['data'] as List<dynamic>; 
    } else {
      print('Failed to load cart giftcards: ${response.statusCode}');
      return null;
    }
  }

  Future<List<dynamic>?> getGiftcards(String senderMobile) async {
    final String url = '${BaseUrl.giftcardBaseUrl}/giftcards/get/$senderMobile';

    final response = await http.get(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      print('Failed to load cart giftcards: ${response.statusCode}');
      return null;
    }
  }

  Future<List<dynamic>?> getReceivedGiftcards(String receiverMobile) async {
    final String url = '${BaseUrl.giftcardBaseUrl}/giftcards/get-received/$receiverMobile';

    final response = await http.get(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      print('Failed to load cart giftcards: ${response.statusCode}');
      return null;
    }
  }

  Future<Map<String, dynamic>> getGiftcardById(int id) async {
    final url = '${BaseUrl.giftcardBaseUrl}/giftcards/get-one/$id';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch giftcard');
    }
  }

}
