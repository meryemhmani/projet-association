import 'TypeProjetCulturel.dart';

class CulturalProject {
  List<String> tags;
  int culturalProjectId;
  String name;
  String slug;
  String description;
  String posterDescription;
  String? poster;
  DateTime startDate;
  DateTime endDate;
  int languageId;
  TypeProjetCulturel? culturalProjectTypeId;

  CulturalProject({
    required this.tags,
    required this.culturalProjectId,
    required this.name,
    required this.slug,
    required this.description,
    required this.posterDescription,
    this.poster,
    required this.startDate,
    required this.endDate,
    required this.languageId,
    required this.culturalProjectTypeId,
  });

  factory CulturalProject.fromJson(Map<String, dynamic> json) {
    return CulturalProject(
      tags: List<String>.from(json['tags'] ?? []),
      culturalProjectId: json['cultural_project_id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      posterDescription: json['poster_description'] ?? '',
      poster: json['poster'],
      startDate: DateTime.tryParse(json['start_date'] ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(json['end_date'] ?? '') ?? DateTime.now(),
      languageId: json['language_id'] ?? 0,
      culturalProjectTypeId: json['cultural_project_type'] != null
          ? TypeProjetCulturel.fromJson(json['cultural_project_type'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "tags": tags,
      "cultural_project_id": culturalProjectId,
      "name": name,
      "slug": slug,
      "description": description,
      "poster_description": posterDescription,
      "poster": poster,
      "start_date": startDate.toIso8601String().split('T').first,
      "end_date": endDate.toIso8601String().split('T').first,
      "language_id": languageId,
      "cultural_project_type": culturalProjectTypeId?.toJson(),
    };
  }
}
