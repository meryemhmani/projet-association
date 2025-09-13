import 'ActivitéCulturel.dart';

class EnregistrementCulturel {
  String name;
  String description;
  String transcription;
  int culturalActivityId;

  EnregistrementCulturel({
    required this.name,
    required this.description,
    required this.transcription,
    required this.culturalActivityId,
  });

  factory EnregistrementCulturel.fromJson(Map<String, dynamic> json) {
    return EnregistrementCulturel(
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      transcription: json['transcription'] ?? '',
      culturalActivityId: json['cultural_activity_id'] is int
          ? json['cultural_activity_id'] as int
          : int.tryParse(json['cultural_activity_id'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "description": description,
      "transcription": transcription,
      "cultural_activity_id": culturalActivityId,
    };
  }
}
