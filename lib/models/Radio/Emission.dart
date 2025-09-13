class Emission {
  final int id;
  final List<String> tags;
  final String name;
  final String slug;
  final String description;
  final String posterDescription;
  final DateTime startDate;
  final int languageId;
  final int emissionTypeId;
  final String languageName;
  final String emissionTypeName;
  final String poster;

  Emission({
    required this.id,
    required this.tags,
    required this.name,
    required this.slug,
    required this.description,
    required this.posterDescription,
    required this.startDate,
    required this.languageId,
    required this.emissionTypeId,
    required this.languageName,
    required this.emissionTypeName,
    required this.poster,
  });

  factory Emission.fromJson(Map<String, dynamic> json) {
    return Emission(
      id: json['id'] ?? '',

      tags:
          (json['tags'] as List<dynamic>?)
              ?.map((t) => t['name']?.toString() ?? '')
              .where((tag) => tag.isNotEmpty)
              .toList() ??
          [],
      name: json['name'] ?? '',
      languageName: json['languageName'] ?? '',
      emissionTypeName: json['emissionTypeName'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      posterDescription: json['poster_description'] ?? '',
      startDate: DateTime.tryParse(json['start_date'] ?? '') ?? DateTime.now(),
      languageId: json['language']?['id'] ?? 0,
      emissionTypeId: json['emission_type']?['id'] ?? 0,
      poster: json['poster'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tags': tags,
      'name': name,
      'slug': slug,
      'description': description,
      'poster_description': posterDescription,
      'start_date': startDate.toIso8601String(),
      'language_id': languageId,
      'emission_type_id': emissionTypeId,
      'poster': poster,
    };
  }
}
