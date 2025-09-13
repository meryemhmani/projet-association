import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../Api/Api.dart';
import '../models/Emojis/emojis.dart';

class HttpException implements Exception {
  final String message;
  final int statusCode;

  HttpException(this.message, {required this.statusCode});

  @override
  String toString() => 'HTTP $statusCode: $message';
}

class RadioService {
  final FlutterSecureStorage storage;

  RadioService(this.storage);

  Future<String> _getCurrentAccountId() async {
    final accountId = await storage.read(key: 'account_id');
    if (accountId == null) throw Exception('Aucun ID de compte trouvé');
    return accountId;
  }

  Future<dynamic> _getRequest(
      String endpoint, {
        Map<String, String> pathParams = const {},
        Map<String, String> queryParams = const {},
      }) async {
    try {
      final accountId = await _getCurrentAccountId();
      final accessToken = await storage.read(key: 'access_token');
      if (accessToken == null) throw Exception('Token d\'accès non trouvé');

      final allParams = {'current_account_id': accountId, ...pathParams};
      final resolvedPath = endpoint.replaceAllMapped(
        RegExp(r'\{(\w+)\}'),
            (match) => Uri.encodeComponent(allParams[match[1]!] ?? match[0]!),
      );

      final url = Uri.parse(
        '${AppConfig.baseUrl}$resolvedPath',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      debugPrint("🌐 GET Request: $url");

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
          'Échec GET: ${response.statusCode} - ${response.reasonPhrase}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      debugPrint("❌ Erreur _getRequest: $e");
      rethrow;
    }
  }

  Future<dynamic> _postRequest(String endpoint, {dynamic body}) async {
    final accountId = await _getCurrentAccountId();
    final accessToken = await storage.read(key: 'access_token');
    if (accessToken == null) throw Exception('Token d\'accès non trouvé');

    final resolvedPath = endpoint.replaceAll('{current_account_id}', accountId);
    final url = Uri.parse('${AppConfig.baseUrl}$resolvedPath');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: body,
    );

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw HttpException(
        'Échec POST: ${response.statusCode} - ${response.reasonPhrase}',
        statusCode: response.statusCode,
      );
    }
  }

  Future<dynamic> _deleteRequest(String endpoint) async {
    final accountId = await _getCurrentAccountId();
    final accessToken = await storage.read(key: 'access_token');
    if (accessToken == null) throw Exception('Token d\'accès non trouvé');

    final resolvedPath = endpoint.replaceAll('{current_account_id}', accountId);
    final url = Uri.parse('${AppConfig.baseUrl}$resolvedPath');

    final response = await http.delete(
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
        'Échec DELETE: ${response.statusCode} - ${response.reasonPhrase}',
        statusCode: response.statusCode,
      );
    }
  }

  // ===== Reportages =====
  Future<List<dynamic>> getReportageList() async {
    final result = await _getRequest(
      '/radio/reportage/list/{current_account_id}/',
    );
    if (result is Map && result['items'] is List) {
      return result['items'];
    } else {
      throw Exception("Format inattendu pour les reportages");
    }
  }

  Future<dynamic> getReportageDetail(String reportageId) async {
    return _getRequest(
      '/radio/reportage/detail/{current_account_id}/{reportage_id}/',
      pathParams: {'reportage_id': reportageId},
    );
  }

  Future<List<EmojiModel>> getReportageEmotionList() async {
    final result = await _getRequest(
      '/radio/reportage/emotion/list/{current_account_id}/',
    );
    if (result is Map && result['items'] is List) {
      return (result['items'] as List)
          .map((e) => EmojiModel.fromJson(e))
          .toList();
    } else {
      throw Exception("Format inattendu pour les émotions de reportage");
    }
  }

  Future<void> setReportageEmotion(
      int reportageId,
      int emotionId,
      int currentAccountId,
      ) async {
    final body = jsonEncode({
      'reportage_id': reportageId,
      'emotion_id': emotionId,
    });

    final url = '/radio/reportage/emotion/set/$currentAccountId/';
    final result = await _postRequest(url, body: body);

    if (result is Map<String, dynamic> && result.containsKey('reportage'))
      return;

    throw Exception(
      "Erreur lors de l'enregistrement de l'emoji. Réponse: $result",
    );
  }

  Future<void> deleteReportageEmotion(String reportageId) async {
    await _deleteRequest(
      '/radio/reportage/emotion/delete/{current_account_id}/$reportageId/',
    );
  }

  Future<dynamic> getReportageEmotionDetail(String reportageId) async {
    return _getRequest(
      '/radio/reportage/emotion/detail/{current_account_id}/{reportage_id}/',
      pathParams: {'reportage_id': reportageId},
    );
  }

  // ===== Types et autres ressources =====
  Future<dynamic> getReportageTypeList() async {
    return _getRequest('/radio/reportage/type/list/{current_account_id}/');
  }

  Future<dynamic> getReportageTypeDetail(String reportageTypeId) async {
    return _getRequest(
      '/radio/reportage/type/detail/{current_account_id}/{reportage_type_id}/',
      pathParams: {'reportage_type_id': reportageTypeId},
    );
  }

  Future<List<EmojiModel>> getEmojisList() async {
    final result = await _getRequest(
      '/setting/emotion/list/{current_account_id}/',
    );
    if (result is Map && result['items'] is List) {
      return (result['items'] as List)
          .map((e) => EmojiModel.fromJson(e))
          .toList();
    } else {
      throw Exception("Format inattendu pour les emojis");
    }
  }

  // ===== Episodes ===== CORRIGÉ
  Future<dynamic> getEpisodeList({int? seasonId}) async {
    try {
      final Map<String, String> queryParams = {};

      if (seasonId != null) {
        queryParams['season_id'] = seasonId.toString();
        debugPrint("📡 Requête API avec season_id: $seasonId");
      }

      final result = await _getRequest(
        '/radio/episode/list/{current_account_id}/',
        queryParams: queryParams,
      );

      debugPrint("✅ Réponse getEpisodeList: ${result.runtimeType}");

      return result;
    } catch (e) {
      debugPrint('❌ Erreur getEpisodeList: $e');
      rethrow;
    }
  }

  Future<dynamic> getEpisodeDetail(String episodeId) async => _getRequest(
    '/radio/episode/detail/{current_account_id}/{episode_id}/',
    pathParams: {'episode_id': episodeId},
  );

  // ===== Episode Emotions =====
  Future<dynamic> getEpisodeEmotionList() async =>
      _getRequest('/radio/episode/emotion/list/{current_account_id}/');

  Future<dynamic> getEpisodeEmotionDetail(String episodeId) async =>
      _getRequest(
        '/radio/episode/emotion/detail/{current_account_id}/{episode_id}/',
        pathParams: {'episode_id': episodeId},
      );

  // ===== Guests =====
  Future<dynamic> getEpisodeGuestList() async =>
      _getRequest('/radio/episode/guest/list/{current_account_id}/');

  Future<dynamic> getEpisodeGuestDetail(String guestId) async => _getRequest(
    '/radio/episode/guest/detail/{current_account_id}/{episode_guest_id}/',
    pathParams: {'episode_guest_id': guestId},
  );

  Future<dynamic> getGuestTypeList() async =>
      _getRequest('/radio/episode/guest/type/list/{current_account_id}/');

  Future<dynamic> getGuestTypeDetail(String guestTypeId) async => _getRequest(
    '/radio/episode/guest/type/detail/{current_account_id}/{guest_type_id}/',
    pathParams: {'guest_type_id': guestTypeId},
  );

  // ===== Seasons ===== CORRIGÉ
  Future<dynamic> getSeasonList(String emissionId) async {
    final result = await _getRequest(
      '/radio/season/list/{current_account_id}/',
      queryParams: {'emission_id': emissionId},
    );

    debugPrint("✅ Réponse getSeasonList: ${result.runtimeType}");
    return result;
  }

  Future<dynamic> getSeasonDetail(String seasonId) async => _getRequest(
    '/radio/season/detail/{current_account_id}/{season_id}/',
    pathParams: {'season_id': seasonId},
  );

  // ===== Emissions =====
  Future<dynamic> getEmissionList() async =>
      _getRequest('/radio/emission/list/{current_account_id}/');

  Future<dynamic> getEmissionDetail(String emissionId) async => _getRequest(
    '/radio/emission/detail/{current_account_id}/{emission_id}/',
    pathParams: {'emission_id': emissionId},
  );

  Future<dynamic> getEmissionTypeList() async =>
      _getRequest('/radio/emission/type/list/{current_account_id}/');

  Future<dynamic> getEmissionTypeDetail(String emissionTypeId) async =>
      _getRequest(
        '/radio/emission/type/detail/{current_account_id}/{emission_type_id}/',
        pathParams: {'emission_type_id': emissionTypeId},
      );
}