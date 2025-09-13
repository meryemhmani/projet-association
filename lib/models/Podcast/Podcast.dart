class Broadcast {
  final int id;
  final List<String> tags;
  final String name;
  final String slug;
  final String description;
  final String transcription;
  final int languageId;
  final String languageName;
  final int broadcastCategoryId;

  Broadcast({
    required this.id,
    required this.tags,
    required this.name,
    required this.slug,
    required this.description,
    required this.transcription,
    required this.languageId,
    required this.languageName,
    required this.broadcastCategoryId,
  });

  factory Broadcast.fromJson(Map<String, dynamic> json) {
    return Broadcast(
      id: _parseInt(json['id']),
      tags: _parseTags(json['tags']),
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      transcription: json['transcription']?.toString() ?? '',
      languageId: json['language']?['id'] ?? 0,
      languageName: json['language']?['name'] ?? '',
      broadcastCategoryId: _parseNestedId(json['broadcast_category']),
    );
  }

  // -- Helpers --
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }

  static int _parseNestedId(dynamic nested) {
    if (nested is Map<String, dynamic>) {
      return _parseInt(nested['id']);
    }
    return 0;
  }

  static List<String> _parseTags(dynamic tags) {
    if (tags is List) {
      return tags.map((e) {
        if (e is String) return e;
        if (e is Map) return e['name']?.toString() ?? '';
        return '';
      }).where((tag) => tag.isNotEmpty).toList();
    }
    return [];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tags': tags.map((e) => {'name': e}).toList(),
      'name': name,
      'slug': slug,
      'description': description,
      'transcription': transcription,
      'language': {'id': languageId, 'name': languageName},
      'broadcast_category_id': broadcastCategoryId,
    };
  }
}
