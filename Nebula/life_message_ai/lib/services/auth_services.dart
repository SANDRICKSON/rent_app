import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:life_message_ai/api/api_list.dart';

class AuthService {
  
  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiList.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['access'] ?? data['token'];
        
        if (token != null) {
          return {
            'success': true,
            'token': token,
            'username': username,
          };
        } else {
          return {
            'success': false,
            'error': 'No token received from server',
          };
        }
      } else {
        final errorData = _parseErrorResponse(response);
        return {
          'success': false,
          'error': errorData['message'],
          'statusCode': response.statusCode,
        };
      }
    } catch (error) {
      print('Login error: $error');
      return {
        'success': false,
        'error': 'Connection error: $error',
      };
    }
  }

  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiList.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
        }),
      );

      print('Register status: ${response.statusCode}');
      print('Register body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': 'Registration successful',
        };
      } else {
        final errorData = _parseErrorResponse(response);
        return {
          'success': false,
          'error': errorData['message'],
          'statusCode': response.statusCode,
          'details': errorData['details'],
        };
      }
    } catch (error) {
      print('Register error: $error');
      return {
        'success': false,
        'error': 'Connection error: $error',
      };
    }
  }

  static Map<String, dynamic> _parseErrorResponse(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      String errorMessage = 'Server error';
      Map<String, dynamic> details = {};

      if (data is Map) {
        if (data.containsKey('detail')) {
          errorMessage = data['detail'].toString();
        } else if (data.containsKey('message')) {
          errorMessage = data['message'].toString();
        } else if (data.containsKey('error')) {
          errorMessage = data['error'].toString();
        } else if (data.containsKey('username')) {
          errorMessage = data['username'][0].toString();
          details['username'] = data['username'];
        } else if (data.containsKey('email')) {
          errorMessage = data['email'][0].toString();
          details['email'] = data['email'];
        } else if (data.containsKey('password')) {
          errorMessage = data['password'][0].toString();
          details['password'] = data['password'];
        } else if (data.isNotEmpty) {
          errorMessage = data.values.first.toString();
        }
        
        // Save all error details
        details.addAll(Map<String, dynamic>.from(data));
      }

      return {
        'message': errorMessage,
        'details': details,
      };
    } catch (e) {
      return {
        'message': 'Error ${response.statusCode}',
        'details': {},
      };
    }
  }

  static Future<Map<String, dynamic>> autoLogin({
    required String username,
    required String password,
  }) async {
    try {
      final loginResponse = await http.post(
        Uri.parse(ApiList.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      print('Auto-login status: ${loginResponse.statusCode}');

      if (loginResponse.statusCode == 200) {
        final loginData = jsonDecode(loginResponse.body);
        final token = loginData['access'] ?? loginData['token'];

        if (token != null) {
          return {
            'success': true,
            'token': token,
            'username': username,
          };
        } else {
          return {
            'success': false,
            'error': 'No token received after registration',
          };
        }
      } else {
        final errorData = _parseErrorResponse(loginResponse);
        return {
          'success': false,
          'error': errorData['message'],
        };
      }
    } catch (e) {
      print('Auto-login failed: $e');
      return {
        'success': false,
        'error': 'Auto-login failed: $e',
      };
    }
  }
}