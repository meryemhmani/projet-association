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

// ================== Modèle Subscription ==================
class Subscription {
  final int id;
  final String level;
  final String startDate;
  final String endDate;

  Subscription({
    required this.id,
    required this.level,
    required this.startDate,
    required this.endDate,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'],
      level: json['level'] ?? '',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
    );
  }
}

// ================== Service Subscription ==================
class SubscriptionService {
  static const String _accountIdKey = 'account_id';
  final FlutterSecureStorage storage;

  SubscriptionService(this.storage);

  Future<String> _getCurrentAccountId() async {
    final accountId = await storage.read(key: _accountIdKey);
    if (accountId == null) throw Exception('Aucun ID de compte trouvé');
    return accountId;
  }

  Future<dynamic> _getRequest(
      String endpoint, {
        Map<String, String> pathParams = const {},
        Map<String, String> queryParams = const {},
      }) async {
    final accountId = await _getCurrentAccountId();
    final accessToken = await storage.read(key: 'access_token');
    if (accessToken == null) throw Exception('Token d\'accès non trouvé');

    final allParams = {'current_account_id': accountId, ...pathParams};
    final resolvedPath = endpoint.replaceAllMapped(
      RegExp(r'\{(\w+)\}'),
          (match) => Uri.encodeComponent(allParams[match[1]!] ?? match[0]!),
    );

    Uri url = Uri.parse('${AppConfig.baseUrl}$resolvedPath');
    if (queryParams.isNotEmpty) {
      url = url.replace(queryParameters: queryParams);
    }

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw HttpException(
        'Erreur GET ${response.statusCode} - ${response.reasonPhrase}',
        statusCode: response.statusCode,
      );
    }
  }

  // ================== Liste de toutes les subscriptions ==================
  Future<List<Subscription>> getAllSubscriptions() async {
    final response = await _getRequest('/account/subscription/all/list/{current_account_id}/');
    if (response is List) {
      return response.map((json) => Subscription.fromJson(json)).toList();
    } else {
      throw HttpException('Réponse inattendue', statusCode: 500);
    }
  }

  // ================== Liste des subscriptions d’un compte ==================
  Future<List<Subscription>> getAccountSubscriptions({required int accountId}) async {
    final response = await _getRequest(
      '/account/subscription/list/{current_account_id}/{account_id}/',
      pathParams: {'account_id': accountId.toString()},
    );
    if (response is List) {
      return response.map((json) => Subscription.fromJson(json)).toList();
    } else {
      throw HttpException('Réponse inattendue', statusCode: 500);
    }
  }

  // ================== Détail d’une subscription ==================
  Future<Subscription> getSubscriptionDetail({required int subscriptionId}) async {
    final response = await _getRequest(
      '/account/subscription/detail/{current_account_id}/{subscription_id}/',
      pathParams: {'subscription_id': subscriptionId.toString()},
    );
    if (response is Map<String, dynamic>) {
      return Subscription.fromJson(response);
    } else {
      throw HttpException('Réponse inattendue', statusCode: 500);
    }
  }

  // ================== Recherche des subscriptions ==================
  Future<List<Subscription>> searchSubscriptions({required String query}) async {
    final response = await _getRequest(
      '/account/subscription/search/{current_account_id}/',
      queryParams: {'query': query},
    );
    if (response is List) {
      return response.map((json) => Subscription.fromJson(json)).toList();
    } else {
      throw HttpException('Réponse inattendue', statusCode: 500);
    }
  }
}
