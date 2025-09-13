class PlaylistModel {
  final String id;
  final String title;
  final String thumbnailUrl;
  final int itemCount;

  PlaylistModel({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.itemCount,
  });

  factory PlaylistModel.fromMap(Map<String, dynamic> map) {
    return PlaylistModel(
      id: map['id'] ?? '',
      title: map['snippet']?['title'] ?? '',
      thumbnailUrl: map['snippet']?['thumbnails']?['high']?['url'] ?? '',
      itemCount: map['contentDetails']?['itemCount'] ?? 0,
    );
  }
}
