import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../Api/Api.dart';

class HttpException implements Exception {
  final String message;
  final int statusCode;

  HttpException(this.message, {required this.statusCode});

  @override
  String toString() => 'HTTP $statusCode: $message';
}

class NotificationService {
  static const String _accountIdKey = 'account_id';
  final FlutterSecureStorage storage;

  NotificationService(this.storage);

  Future<String> _getCurrentAccountId() async {
    final accountId = await storage.read(key: _accountIdKey);
    if (accountId == null) {
      throw Exception('Aucun ID de compte trouvé dans le stockage sécurisé');
    }
    return accountId;
  }

  Future<String> _getAccessToken() async {
    final accessToken = await storage.read(key: 'access_token');
    if (accessToken == null) {
      throw Exception('Token d\'accès non trouvé dans le stockage sécurisé');
    }
    return accessToken;
  }

  Future<dynamic> _sendRequest(
    String method,
    String endpoint, {
    Map<String, String> pathParams = const {},
    Map<String, dynamic>? body,
  }) async {
    final accountId = await _getCurrentAccountId();
    final accessToken = await _getAccessToken();

    final allParams = {'current_account_id': accountId, ...pathParams};

    String resolvedPath = endpoint.replaceAllMapped(
      RegExp(r'\{(\w+)\}'),
      (match) => Uri.encodeComponent(allParams[match[1]!] ?? match[0]!),
    );

    final url = Uri.parse('${AppConfig.baseUrl}/setting$resolvedPath');

    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $accessToken',
    };

    http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await http
              .get(url, headers: headers)
              .timeout(const Duration(seconds: 10));
          break;
        case 'POST':
          response = await http
              .post(url, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(const Duration(seconds: 10));
          break;
        case 'PUT':
          response = await http
              .put(url, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(const Duration(seconds: 10));
          break;
        case 'PATCH':
          response = await http
              .patch(url, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(const Duration(seconds: 10));
          break;
        case 'DELETE':
          response = await http
              .delete(url, headers: headers)
              .timeout(const Duration(seconds: 10));
          break;
        default:
          throw Exception("Méthode HTTP non supportée : $method");
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.body.isNotEmpty
            ? jsonDecode(utf8.decode(response.bodyBytes))
            : null;
      } else {
        throw HttpException(
          'Erreur ${response.statusCode} - ${response.reasonPhrase}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<dynamic>> searchNotifications() async {
    final response = await _sendRequest(
      'GET',
      '/notification/search/{current_account_id}/',
    );
    return response is List ? response : (response['data'] ?? []);
  }

  Future<dynamic> createNotification(
    Map<String, dynamic> notificationData,
  ) async {
    return _sendRequest(
      'POST',
      '/notification/create/{current_account_id}/',
      body: notificationData,
    );
  }

  Future<dynamic> updateNotification(
    Map<String, dynamic> notificationData,
  ) async {
    return _sendRequest(
      'PUT',
      '/notification/update/{current_account_id}/',
      body: notificationData,
    );
  }

  Future<dynamic> readNotification(Map<String, dynamic> data) async {
    return _sendRequest(
      'PATCH',
      '/notification/read/{current_account_id}/',
      body: data,
    );
  }

  Future<dynamic> deleteNotification(String notificationId) async {
    return _sendRequest(
      'DELETE',
      '/notification/delete/{current_account_id}/{notification_id}/',
      pathParams: {'notification_id': notificationId},
    );
  }
}
