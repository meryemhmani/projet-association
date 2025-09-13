import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../Api/Api.dart'; // Contient baseUrl

class AuthService {
  final FlutterSecureStorage storage;

  AuthService(this.storage);

  Future<Map<String, dynamic>> login(String username, String password) async {
    final url = Uri.parse('${AppConfig.baseUrl}/account/token/pair');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      await storage.write(key: 'access_token', value: data['access']);
      await storage.write(key: 'refresh_token', value: data['refresh']);
      return {'success': true, 'access': data['access']};
    } else {
      return {'success': false, 'message': response.body};
    }
  }

  Future<Map<String, dynamic>> fetchUser(
    String accessToken,
    String username,
  ) async {
    final url = Uri.parse('${AppConfig.baseUrl}/account/sign/$username/');

    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    if (response.statusCode == 200) {
      final userData = json.decode(response.body);
      await storage.write(key: 'account_id', value: userData['id'].toString());
      return {'success': true, 'data': userData};
    } else {
      return {'success': false, 'message': 'Erreur: ${response.statusCode}'};
    }
  }
}
