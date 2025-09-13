class Episode {
  final List<int> tags; // Changé de String à int (pour stocker les IDs)
  final String name;
  final String description;
  final String slug;
  final String transcription;
  final int emissionId;
  final int seasonId;
  final int id; // Ajouté (présent dans la réponse API)
  final bool isApprovedContent; // Ajouté
  final bool isPublicContent; // Ajouté (correction orthographique)
  final bool isPublished; // Ajouté

  Episode({
    required this.tags,
    required this.name,
    required this.description,
    required this.slug,
    required this.transcription,
    required this.emissionId,
    required this.seasonId,
    required this.id,
    required this.isApprovedContent,
    required this.isPublicContent,
    required this.isPublished,
  });

  factory Episode.fromJson(Map<String, dynamic> json) {
    return Episode(
      tags:
          (json['tags'] as List<dynamic>?) // Extraction des IDs de tags
              ?.map((tag) => tag['id'] as int)
              .toList() ??
          [],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      slug: json['slug'] ?? '',
      transcription: json['transcription'] ?? '',
      emissionId: json['emission']?['id'] as int? ?? 0,
      // Accès imbriqué
      seasonId: json['season']?['id'] as int? ?? 0,
      // Accès imbriqué
      id: json['id'] as int? ?? 0,
      isApprovedContent: json['is_approved_content'] as bool? ?? false,
      isPublicContent: json['is_pubic_content'] as bool? ?? false,
      // Notez l'orthographe API
      isPublished: json['is_published'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tags': tags,
      'name': name,
      'description': description,
      'slug': slug,
      'transcription': transcription,
      'emission_id': emissionId,
      'season_id': seasonId,
      'id': id,
      'is_approved_content': isApprovedContent,
      'is_pubic_content': isPublicContent,
      // Conserve l'orthographe originale de l'API
      'is_published': isPublished,
    };
  }
}
