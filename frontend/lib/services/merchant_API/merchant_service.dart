import 'dart:convert';
import 'package:http/http.dart' as http;
import '../base_url.dart';

class MerchantService {
  Future<bool> createMerchant(Map<String, dynamic> merchantData) async {
    final String url = '${BaseUrl.merchantBaseUrl}/merchants/create';

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(merchantData),
    );

    print('Response Status: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode == 201) {
      return true;
    } else {
      return false;
    }
  }

  Future<http.Response> getMerchants() async {
    final String url = '${BaseUrl.merchantBaseUrl}/merchants/get-all';

    return await http.get(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
    );
  }

  Future<http.Response> getMerchantsByCategory() async {
    final String url = '${BaseUrl.merchantBaseUrl}/merchants/grouped-by-category';

    return await http.get(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
    );
  }

  Future<http.Response> getMerchantById(int id) async {
    final String url = '${BaseUrl.merchantBaseUrl}/merchants/$id';

    return await http.get(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
    );
  }

}
