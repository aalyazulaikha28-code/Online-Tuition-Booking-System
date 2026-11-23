import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Android Emulator:
  static const String baseUrl = 'http://10.0.2.2:3000/api';
  // Flutter Web / Chrome on same computer:
  //static const String baseUrl = 'http://localhost:3000/api';

  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
    String? phoneNumber,
    String? icNumber,
  }) async {
    final url = Uri.parse('$baseUrl/auth/register');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'phoneNumber': phoneNumber,
        'password': password,
        'role': role,
        'icNumber': icNumber,
      }),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return responseData;
    } else {
      throw Exception(
        responseData['message'] ?? "Registration failed.",
      );
    }
  }

static Future<Map<String, dynamic>> login({
  required String email,
  required String password,
}) async {
  final url = Uri.parse('$baseUrl/auth/login');

  final response = await http.post(
    url,
    headers: {
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'email': email,
      'password': password,
    }),
  );

  final responseData = jsonDecode(response.body);

  if (response.statusCode == 200) {
    return responseData;
  } else {
    throw Exception(
      responseData['message'] ?? 'Login failed.',
    );
  }
}

}