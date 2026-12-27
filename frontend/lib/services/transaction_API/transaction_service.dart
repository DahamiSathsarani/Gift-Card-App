import 'dart:convert';
import 'package:http/http.dart' as http;
import '../base_url.dart';

class TransactionService {
  Future<Map<String, dynamic>?> createTransaction({
    required String senderMobile,
    required int merchantId,
    required double total,
    required List<int> giftcards,
  }) async {
    final String url = '${BaseUrl.transactionBaseUrl}/transactions/create';

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'sender_mobile': senderMobile,
          'merchant_id': merchantId,
          'amount': total,
          'giftcard_ids': giftcards,
        }),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print('Failed to create transaction: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error: $e');
      return null;
    }
  }
}
