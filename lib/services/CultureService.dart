import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../Api/Api.dart';
import '../models/Culture/ProduitCulturel.dart';

class HttpException implements Exception {
  final String message;
  final int statusCode;

  HttpException(this.message, {required this.statusCode});

  @override
  String toString() => 'HTTP $statusCode: $message';
}

class CultureService {
  static const String _accountIdKey = 'account_id';
  final FlutterSecureStorage storage;

  CultureService(this.storage);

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
    try {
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
        '${AppConfig.baseUrl}/culture$resolvedPath',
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
    } catch (e) {
      rethrow;
    }
  }

  List<dynamic> _extractListFromResponse(dynamic response) {
    if (response is Map<String, dynamic>) {
      if (response.containsKey('data')) {
        return response['data'] as List<dynamic>;
      } else if (response.containsKey('records')) {
        return response['records'] as List<dynamic>;
      } else if (response.containsKey('results')) {
        return response['results'] as List<dynamic>;
      } else if (response.containsKey('items')) {
        return response['items'] as List<dynamic>;
      }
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

  Future<dynamic> getParticipationTypeList() async {
    return _getRequest('/participation/type/list/{current_account_id}/');
  }

  Future<List<dynamic>> getCulturalActivityList() async {
    return _getListRequest('/activity/list/{current_account_id}/');
  }

  Future<dynamic> getCulturalActivityDetail(String culturalActivityId) async {
    return _getRequest(
      '/activity/detail/{current_account_id}/{activity_id}/',
      pathParams: {'activity_id': culturalActivityId},
    );
  }

  Future<List<dynamic>> getCulturalActivityTypeList() async {
    return _getListRequest('/activity/type/list/{current_account_id}/');
  }

  Future<dynamic> getCulturalActivityTypeDetail(String typeId) async {
    return _getRequest(
      '/activity/type/detail/{current_account_id}/{type_id}/',
      pathParams: {'type_id': typeId},
    );
  }

  Future<dynamic> getCulturalActivityEmotionList() async {
    return _getRequest('/activity/emotion/list/{current_account_id}/');
  }

  Future<dynamic> getCulturalActivityEmotionDetail(String emotionId) async {
    return _getRequest(
      '/activity/emotion/detail/{current_account_id}/{emotion_id}/',
      pathParams: {'emotion_id': emotionId},
    );
  }

  Future<List<dynamic>> getCulturalRecordList({int? culturalActivityId}) async {
    Map<String, String> queryParams = {};
    if (culturalActivityId != null) {
      queryParams['cultural_activity_id'] = culturalActivityId.toString();
    }

    return _getListRequest(
      '/record/list/{current_account_id}/',
      queryParams: queryParams,
    );
  }

  Future<dynamic> getCulturalRecordDetailAdmin(String culturalRecordId) async {
    return _getRequest(
      '/record/detail/admin/{current_account_id}/{record_id}/',
      pathParams: {'record_id': culturalRecordId},
    );
  }

  Future<dynamic> getParticipationTypeDetail(String participationTypeId) async {
    return _getRequest(
      '/participation/type/detail/{current_account_id}/{participation_type_id}/',
      pathParams: {'participation_type_id': participationTypeId},
    );
  }

  Future<dynamic> getCulturalRecordDetail(String culturalRecordId) async {
    return _getRequest(
      '/record/detail/{current_account_id}/{record_id}/',
      pathParams: {'record_id': culturalRecordId},
    );
  }

  Future<dynamic> getCulturalRecordEmotionList() async {
    return _getRequest('/record/emotion/list/{current_account_id}/');
  }

  Future<dynamic> getCulturalRecordEmotionDetail(String emotionId) async {
    return _getRequest(
      '/record/emotion/detail/{current_account_id}/{emotion_id}/',
      pathParams: {'emotion_id': emotionId},
    );
  }

  Future<List<dynamic>> getCulturalProjectList() async {
    return _getListRequest('/project/list/{current_account_id}/');
  }

  Future<List<dynamic>> getCulturalProjectTypeList() async {
    return _getListRequest('/project/type/list/{current_account_id}/');
  }

  Future<dynamic> getCulturalProjectDetail(String culturalProjectId) async {
    return _getRequest(
      '/project/detail/{current_account_id}/{project_id}/',
      pathParams: {'project_id': culturalProjectId},
    );
  }

  Future<List<ProduitCulturel>> getProduitsByCulturalProject(
    int projectId,
  ) async {
    final dynamicList = await _getListRequest(
      '/product/list/{current_account_id}/',
      queryParams: {'cultural_project_id': projectId.toString()},
    );

    return dynamicList.map<ProduitCulturel>((json) {
      return ProduitCulturel.fromJson(json);
    }).toList();
  }

  Future<Map<String, dynamic>> getCulturalProjectTypeDetail(
    String culturalProjectTypeId,
  ) async {
    final response = await _getRequest(
      '/project/type/detail/{current_account_id}/{type_id}/',
      pathParams: {'type_id': culturalProjectTypeId},
    );

    if (response is Map<String, dynamic>) {
      return response;
    } else {
      throw Exception("Format de réponse inattendu : $response");
    }
  }

  Future<dynamic> getCulturalProjectEmotionList() async {
    return _getRequest('/project/emotion/list/{current_account_id}/');
  }

  Future<dynamic> getCulturalProjectEmotionDetail(String emotionId) async {
    return _getRequest(
      '/project/emotion/detail/{current_account_id}/{emotion_id}/',
      pathParams: {'emotion_id': emotionId},
    );
  }

  Future<List<ProduitCulturel>> getCulturalProductList() async {
    final dynamicList = await _getListRequest(
      '/product/list/{current_account_id}/',
    );

    return dynamicList.map<ProduitCulturel>((json) {
      return ProduitCulturel.fromJson(json);
    }).toList();
  }

  Future<dynamic> getCulturalProductDetail(String culturalProductId) async {
    return _getRequest(
      '/product/detail/{current_account_id}/{product_id}/',
      pathParams: {'product_id': culturalProductId},
    );
  }

  Future<dynamic> getCulturalProductEmotionList() async {
    return _getRequest('/product/emotion/list/{current_account_id}/');
  }

  Future<dynamic> getCulturalProductEmotionDetail(String emotionId) async {
    return _getRequest(
      '/product/emotion/detail/{current_account_id}/{emotion_id}/',
      pathParams: {'emotion_id': emotionId},
    );
  }
}
