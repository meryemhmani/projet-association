import 'package:radioweb/models/youtube/video_model.dart';

class Channel {
  final String id;
  final String title;
  final String profilePictureUrl;
  final String subscriberCount;
  final String videoCount;
  final String uploadPlaylistId;
  List<VideoModel> videos;

  Channel({
    required this.id,
    required this.title,
    required this.profilePictureUrl,
    required this.subscriberCount,
    required this.videoCount,
    required this.uploadPlaylistId,
    this.videos = const [],
  });

  factory Channel.fromMap(Map<String, dynamic> map) {
    return Channel(
      id: map['id'] ?? '',
      title: map['snippet']?['title'] ?? '',
      profilePictureUrl:
          map['snippet']?['thumbnails']?['default']?['url'] ?? '',
      subscriberCount: map['statistics']?['subscriberCount'] ?? '0',
      videoCount: map['statistics']?['videoCount'] ?? '0',
      uploadPlaylistId:
          map['contentDetails']?['relatedPlaylists']?['uploads'] ?? '',
    );
  }
}
