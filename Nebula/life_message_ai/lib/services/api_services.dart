import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:life_message_ai/api/api_list.dart';

class ApiService {
  final String token;

  ApiService(this.token);

  // ===============================
  // GENERATE MESSAGE
  // ===============================
  Future<Map<String, dynamic>> generateMessage({
    required String description,
    required String tone,
    required String outputLanguage,
    File? image,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiList.generateMessage),
      );

      request.headers['Authorization'] = 'Bearer $token';

      request.fields.addAll({
        'description': description,
        'tone': tone,
        'output_language': outputLanguage,
      });

      if (image != null) {
        request.files.add(
          await http.MultipartFile.fromPath('image', image.path),
        );
      }

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();
      final data = jsonDecode(responseBody);

      if (streamedResponse.statusCode == 200) {
        return {'success': true, 'data': data};
      }

      return _error(
        data['detail'],
        streamedResponse.statusCode,
      );
    } catch (e) {
      return _exception(e);
    }
  }

  // ===============================
  // REFINE MESSAGE
  // ===============================
  Future<Map<String, dynamic>> refineMessage({
    required String originalText,
    required String feedback,
    required String language,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiList.refineMessage),
        headers: _jsonHeaders,
        body: jsonEncode({
          'original_text': originalText,
          'feedback': feedback,
          'language': language,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      }

      return _error(data['detail'], response.statusCode);
    } catch (e) {
      return _exception(e);
    }
  }

  // ===============================
  // GENERATE MEME / IMAGE
  // ===============================
  Future<Map<String, dynamic>> generateMeme({
    required String text,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiList.generateMeme),
        headers: _jsonHeaders,
        body: jsonEncode({'text': text}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      }

      return _error(data['detail'], response.statusCode);
    } catch (e) {
      return _exception(e);
    }
  }

  // ===============================
  // HEADERS
  // ===============================
  Map<String, String> get _jsonHeaders => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

  // ===============================
  // ERROR HELPERS
  // ===============================
  Map<String, dynamic> _error(dynamic message, int code) {
    return {
      'success': false,
      'error': message ?? 'Unknown error',
      'statusCode': code,
    };
  }

  Map<String, dynamic> _exception(Object e) {
    return {
      'success': false,
      'error': e.toString(),
      'statusCode': 0,
    };
  }
}
