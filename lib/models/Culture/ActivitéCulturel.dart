import 'package:radioweb/models/Culture/TypeActiviteCulturel.dart';

class CulturalActivity {
  int culturalActivityId;
  List<String> tags;
  String name;
  String slug;
  String description;
  String posterDescription;
  DateTime date;
  int languageId;
  TypeActiviteCulturel? culturalActivityType;
  String? poster;

  CulturalActivity({
    required this.culturalActivityId,
    required this.tags,
    required this.name,
    required this.slug,
    required this.description,
    required this.posterDescription,
    required this.date,
    required this.languageId,
    required this.culturalActivityType,
    this.poster,
  });

  factory CulturalActivity.fromJson(Map<String, dynamic> json) {
    return CulturalActivity(
      culturalActivityId: json['culturalActivityId'] ?? 0,
      tags: (json['tags'] as List<dynamic>)
          .map((tag) => tag['name'] as String)
          .toList(),
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      posterDescription: json['poster_description'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toString()),
      languageId: (json['language_id'] != null && json['language_id'] is Map)
          ? (json['language_id']['id'] ?? 0)
          : (json['language_id'] ?? 0),
      culturalActivityType: json['cultural_activity_type'] != null
          ? TypeActiviteCulturel.fromJson(json['cultural_activity_type'])
          : null,
      poster: json['poster'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "culturalActivityId": culturalActivityId,
      "tags": tags,
      "name": name,
      "slug": slug,
      "description": description,
      "poster_description": posterDescription,
      "date": date.toIso8601String(),
      "language_id": languageId,
      "cultural_activity_type_id": culturalActivityType?.toJson(),
      "poster": poster,
    };
  }
}
