class Reportage {
  final int id;
  final List<String> tags;
  final String name;
  final String slug;
  final String description;
  final String transcription;
  final DateTime publishingDate;
  final DateTime onlineDate;
  final int languageId;
  final String languageName;
  final int reportageTypeId;
  final String reportageTypeName;
  final int episodeId;

  Reportage({
    required this.id,
    required this.tags,
    required this.name,
    required this.slug,
    required this.description,
    required this.transcription,
    required this.publishingDate,
    required this.onlineDate,
    required this.languageId,
    required this.languageName,
    required this.reportageTypeId,
    required this.reportageTypeName,
    required this.episodeId,
  });

  factory Reportage.fromJson(Map<String, dynamic> json) {
    return Reportage(
      tags: (json['tags'] as List<dynamic>?)
          ?.map((tag) => tag['name'].toString())
          .toList() ??
          [],
      id:json['id'],
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      transcription: json['transcription'] ?? '',
      publishingDate: DateTime.tryParse(json['publishing_date'] ?? '') ?? DateTime.now(),
      onlineDate: DateTime.tryParse(json['online_date'] ?? '') ?? DateTime.now(),
      languageId: json['language']?['id'] ?? 0,
      languageName: json['language']?['name'] ?? '',
      reportageTypeId: json['reportage_type']?['id'] ?? 0,
      reportageTypeName: json['reportage_type']?['name'] ?? '',
      episodeId: json['episode']?['id'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tags': tags.map((e) => {'name': e}).toList(),
      'name': name,
      'slug': slug,
      'description': description,
      'transcription': transcription,
      'publishing_date': publishingDate.toIso8601String(),
      'online_date': onlineDate.toIso8601String(),
      'language': {'id': languageId, 'name': languageName},
      'reportage_type': {'id': reportageTypeId, 'name': reportageTypeName},
      'episode': {'id': episodeId},
    };
  }
}
