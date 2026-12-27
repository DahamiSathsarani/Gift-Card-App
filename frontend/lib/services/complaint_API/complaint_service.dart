import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../base_url.dart';

class ComplaintService {
  Future<Map<String, dynamic>?> createComplaint({
    required Map<String, dynamic> complaintData,
    File? screenshotFile,
  }) async {
    final url = Uri.parse('${BaseUrl.complaintBaseUrl}/reports/create');

    try {
      var request = http.MultipartRequest('POST', url);

      complaintData.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      if (screenshotFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('screenshot', screenshotFile.path),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print('Complaint submission failed: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception while submitting complaint: $e');
      return null;
    }
  }
}
