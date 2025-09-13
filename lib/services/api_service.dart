import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../Api/Api.dart';
import '../models/youtube/channel_model.dart';
import '../models/youtube/playlist_model.dart';
import '../models/youtube/video_model.dart';

class APIService {
  APIService._instantiate();

  static APIService? _instance;

  factory APIService() {
    _instance ??= APIService._instantiate();
    return _instance!;
  }

  final String _baseUrl = 'www.googleapis.com';
  String _nextPageToken = '';

  /// Récupérer infos chaîne
  Future<Channel> fetchChannel({required String channelId}) async {
    final parameters = {
      'part': 'snippet,contentDetails,statistics',
      'id': channelId,
      'key': Config.youtubeApiKey,
    };

    final uri = Uri.https(_baseUrl, '/youtube/v3/channels', parameters);
    final response = await http.get(
      uri,
      headers: {HttpHeaders.contentTypeHeader: 'application/json'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body)['items'][0];
      final channel = Channel.fromMap(data);

      channel.videos = await fetchVideosFromPlaylist(
        playlistId: channel.uploadPlaylistId,
      );

      return channel;
    } else {
      final error = json.decode(response.body)['error']['message'];
      throw Exception('Erreur fetchChannel: $error');
    }
  }

  /// Récupérer vidéos d’une playlist
  Future<List<VideoModel>> fetchVideosFromPlaylist({
    required String playlistId,
  }) async {
    final parameters = {
      'part': 'snippet',
      'playlistId': playlistId,
      'maxResults': '8',
      'pageToken': _nextPageToken,
      'key': Config.youtubeApiKey,
    };

    final uri = Uri.https(_baseUrl, '/youtube/v3/playlistItems', parameters);
    final response = await http.get(
      uri,
      headers: {HttpHeaders.contentTypeHeader: 'application/json'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      _nextPageToken = data['nextPageToken'] ?? '';
      final videosJson = data['items'] as List<dynamic>;
      return videosJson
          .map<VideoModel>((json) => VideoModel.fromMap(json['snippet']))
          .toList();
    } else {
      final error = json.decode(response.body)['error']['message'];
      throw Exception('Erreur fetchVideosFromPlaylist: $error');
    }
  }

  /// Récupérer playlists d’une chaîne
  Future<List<PlaylistModel>> fetchPlaylists({
    required String channelId,
  }) async {
    final parameters = {
      'part': 'snippet,contentDetails',
      'channelId': channelId,
      'maxResults': '10',
      'key': Config.youtubeApiKey,
    };

    final uri = Uri.https(_baseUrl, '/youtube/v3/playlists', parameters);
    final response = await http.get(
      uri,
      headers: {HttpHeaders.contentTypeHeader: 'application/json'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final playlistsJson = data['items'] as List<dynamic>;
      return playlistsJson
          .map<PlaylistModel>((json) => PlaylistModel.fromMap(json))
          .toList();
    } else {
      final error = json.decode(response.body)['error']['message'];
      throw Exception('Erreur fetchPlaylists: $error');
    }
  }
}
