import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../Api/Api.dart';
import '../models/Podcast/Podcast.dart';
import '../models/Emojis/emojis.dart';

class HttpException implements Exception {
  final String message;
  final int statusCode;

  HttpException(this.message, {required this.statusCode});

  @override
  String toString() => 'HTTP $statusCode: $message';
}

class BroadcastService {
  static const String _accountIdKey = 'account_id';
  final FlutterSecureStorage storage;

  BroadcastService(this.storage);

  Future<String> _getCurrentAccountId() async {
    final accountId = await storage.read(key: _accountIdKey);
    if (accountId == null) {
      throw Exception('Aucun ID de compte trouvé dans le stockage sécurisé');
    }
    return accountId;
  }

  Future<dynamic> _getRequest(
    String endpoint, {
    Map<String, String> pathParams = const {},
    Map<String, String> queryParams = const {},
  }) async {
    final accountId = await _getCurrentAccountId();
    final accessToken = await storage.read(key: 'access_token');
    if (accessToken == null) {
      throw Exception('Token d\'accès non trouvé dans le stockage sécurisé');
    }

    final allParams = {'current_account_id': accountId, ...pathParams};
    String resolvedPath = endpoint.replaceAllMapped(
      RegExp(r'\{(\w+)\}'),
      (match) => Uri.encodeComponent(allParams[match[1]!] ?? match[0]!),
    );

    final url = Uri.parse(
      '${AppConfig.baseUrl}/broadcast$resolvedPath',
    ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

    final response = await http
        .get(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw HttpException(
        'Échec de la requête GET: ${response.statusCode} - ${response.reasonPhrase}',
        statusCode: response.statusCode,
      );
    }
  }

  Future<dynamic> _postRequest(
    String endpoint, {
    Map<String, String> pathParams = const {},
    Map<String, dynamic> body = const {},
  }) async {
    final accountId = await _getCurrentAccountId();
    final accessToken = await storage.read(key: 'access_token');
    if (accessToken == null) {
      throw Exception('Token d\'accès non trouvé dans le stockage sécurisé');
    }

    final allParams = {'current_account_id': accountId, ...pathParams};
    String resolvedPath = endpoint.replaceAllMapped(
      RegExp(r'\{(\w+)\}'),
      (match) => Uri.encodeComponent(allParams[match[1]!] ?? match[0]!),
    );

    final url = Uri.parse('${AppConfig.baseUrl}/broadcast$resolvedPath');

    final response = await http
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw HttpException(
        'Échec de la requête POST: ${response.statusCode} - ${response.reasonPhrase}',
        statusCode: response.statusCode,
      );
    }
  }

  Future<dynamic> _deleteRequest(
    String endpoint, {
    Map<String, String> pathParams = const {},
  }) async {
    final accountId = await _getCurrentAccountId();
    final accessToken = await storage.read(key: 'access_token');
    if (accessToken == null) {
      throw Exception('Token d\'accès non trouvé dans le stockage sécurisé');
    }

    final allParams = {'current_account_id': accountId, ...pathParams};
    String resolvedPath = endpoint.replaceAllMapped(
      RegExp(r'\{(\w+)\}'),
      (match) => Uri.encodeComponent(allParams[match[1]!] ?? match[0]!),
    );

    final url = Uri.parse('${AppConfig.baseUrl}/broadcast$resolvedPath');

    final response = await http
        .delete(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200 || response.statusCode == 204) {
      return jsonDecode(
        response.body.isNotEmpty ? utf8.decode(response.bodyBytes) : '{}',
      );
    } else {
      throw HttpException(
        'Échec de la requête DELETE: ${response.statusCode} - ${response.reasonPhrase}',
        statusCode: response.statusCode,
      );
    }
  }

  List<dynamic> _extractListFromResponse(dynamic response) {
    if (response is Map<String, dynamic>) {
      if (response.containsKey('data'))
        return response['data'] as List<dynamic>;
      if (response.containsKey('records'))
        return response['records'] as List<dynamic>;
      if (response.containsKey('results'))
        return response['results'] as List<dynamic>;
      if (response.containsKey('items'))
        return response['items'] as List<dynamic>;
    }
    return response is List ? response : [];
  }

  Future<List<dynamic>> _getListRequest(
    String endpoint, {
    Map<String, String> pathParams = const {},
    Map<String, String> queryParams = const {},
  }) async {
    final response = await _getRequest(
      endpoint,
      pathParams: pathParams,
      queryParams: queryParams,
    );
    return _extractListFromResponse(response);
  }

  // ================== Emojis ==================
  Future<List<dynamic>> getBroadcastEmotionList() async {
    return _getListRequest('/emotion/list/{current_account_id}/');
  }

  Future<dynamic> getBroadcastEmotionDetail(
    String broadcastId,
    int? currentAccountId,
  ) async {
    final accountId = await _getCurrentAccountId();
    return _getRequest('/emotion/detail/$accountId/$broadcastId/');
  }

  Future<void> setBroadcastEmotion(String broadcastId, String emotionId) async {
    final accountId = await _getCurrentAccountId();
    final body = {'broadcast_id': broadcastId, 'emotion_id': emotionId};
    await _postRequest('/emotion/set/$accountId/', body: body);
  }

  Future<dynamic> deleteBroadcastEmotion(String broadcastId) async {
    return _deleteRequest(
      '/emotion/delete/{current_account_id}/{broadcast_id}/',
      pathParams: {'broadcast_id': broadcastId},
    );
  }

  // ================== Category ==================
  Future<List<dynamic>> getBroadcastCategoryList() async {
    return _getListRequest('/category/list/{current_account_id}/');
  }

  Future<dynamic> getBroadcastCategoryDetail(String categoryId) async {
    return _getRequest(
      '/category/detail/{current_account_id}/{broadcast_category_id}/',
      pathParams: {'broadcast_category_id': categoryId},
    );
  }

  // ================== Broadcast ==================
  Future<List<Broadcast>> getBroadcastList() async {
    final response = await _getListRequest('/list/{current_account_id}/');

    if (response is List) {
      return response
          .map((item) => Broadcast.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw Exception("Format inattendu pour les podcasts: $response");
  }

  Future<dynamic> getBroadcastDetail(String broadcastId) async {
    return _getRequest(
      '/detail/{current_account_id}/{broadcast_id}/',
      pathParams: {'broadcast_id': broadcastId},
    );
  }
}
