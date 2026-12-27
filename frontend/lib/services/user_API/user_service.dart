import 'dart:convert';
import 'package:http/http.dart' as http;
import '../base_url.dart';
import 'dart:io';

class UserService {
  Future<bool> registerUser(String phoneNumber) async {
    final String url = '${BaseUrl.userBaseUrl}/users/register-mobile';
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'mobile_number': phoneNumber}),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('Register Error: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> loginUser(String phoneNumber, String password) async {
    final String url = '${BaseUrl.userBaseUrl}/users/login';

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'mobile_number': phoneNumber,
        'password': password,
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Login failed: ${response.statusCode} - ${response.body}');
    }
  }

  Future<bool> updateUser(Map<String, dynamic> userData, File? imageFile) async {
    final url = Uri.parse('${BaseUrl.userBaseUrl}/users/update-user');

    try {
      var request = http.MultipartRequest('PUT', url);

      userData.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('profile_picture', imageFile.path),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return true;
      } else {
        print('Error: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error: $e');
      return false;
    }
  }

  Future<http.Response> getUserDetails(String phoneNumber) async {
    final String url = '${BaseUrl.userBaseUrl}/users/get-user/$phoneNumber';

    return await http.get(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
    );
  }

  Future<bool> generateOtp(String phoneNumber) async {
    final String url = '${BaseUrl.userBaseUrl}/users/generate-otp';

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'mobile_number': phoneNumber}),
    );

    print('Response Status: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode == 201) {
      return true;
    } else {
      return false;
    }
  }

  Future<http.Response> verifyOtp(String phoneNumber, String otp) async {
    final String url = '${BaseUrl.userBaseUrl}/users/verify-otp';

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'mobile_number': phoneNumber, 'otp': otp}),
    );

    return response;
  }

  Future<http.Response> deleteAccount(String mobileNumber, String reason) async {
    final String url = '${BaseUrl.userBaseUrl}/users/delete/$mobileNumber';

    final response = await http.patch(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'reason': reason}),
    );
    return response;
  }

  Future<bool> resetPassword(String phoneNumber, String newPassword) async {
    final String url = '${BaseUrl.userBaseUrl}/users/reset-password';

    final response = await http.post(
      Uri.parse(url),
      body: json.encode({
        'mobile_number': phoneNumber,
        'newPassword': newPassword,
      }),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 201) {
      return true;
    } else {
      return false;
    }
  }

  Future<http.Response> getAllUsers() async {
    final String url = '${BaseUrl.userBaseUrl}/users/get-all';

     return await http.get(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
    );
  }

   Future<bool> createAppRating({required String userMobile, required int rating,}) async {
    final String url = '${BaseUrl.userBaseUrl}/ratings/create';

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json',},
        body: jsonEncode({
          'user_mobile': userMobile,
          'rating': rating,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        print("Rating submitted successfully.");
        return true;
      } else {
        print("Failed to submit rating: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error submitting rating: $e");
      return false;
    }
  }

  Future<int?> getUserRating(String userMobile) async {
    final String url = '${BaseUrl.userBaseUrl}/ratings/$userMobile';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['rating']; 
    } else {
      return null;
    }
  }

  Future<bool> updatePassword(String mobileNumber, String oldPassword, String newPassword) async {
    final String url = '${BaseUrl.userBaseUrl}/users/update-password';

    try {
      final response = await http.put(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'mobile_number': mobileNumber,
          'old_password': oldPassword,
          'new_password': newPassword,
        }),
      );

      if (response.statusCode == 200) {
        print("Password updated successfully.");
        return true;
      } else {
        print("Failed to update password: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error updating password: $e");
      return false;
    }
  }

}
