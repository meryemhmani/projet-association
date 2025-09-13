class VideoModel {
  final String id;
  final String title;
  final String thumbnailUrl;
  final String channelTitle;

  VideoModel({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.channelTitle,
  });

  factory VideoModel.fromMap(Map<String, dynamic> map) {
    // Vérifie où se trouve l'ID
    String videoId = '';
    if (map['resourceId'] != null) {
      // playlistItems
      videoId = map['resourceId']['videoId'] ?? '';
    } else if (map['id'] != null && map['id']['videoId'] != null) {
      // search
      videoId = map['id']['videoId'] ?? '';
    }

    return VideoModel(
      id: videoId,
      title: map['title'] ?? '',
      thumbnailUrl: map['thumbnails']?['high']?['url'] ?? '',
      channelTitle: map['channelTitle'] ?? '',
    );
  }
}
