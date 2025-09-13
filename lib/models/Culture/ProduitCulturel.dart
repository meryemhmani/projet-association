class ProduitCulturel {
  String name;
  String description;
  String transcription;
  int culturalProjectId;

  ProduitCulturel({
    required this.name,
    required this.description,
    required this.transcription,
    required this.culturalProjectId,
  });

  factory ProduitCulturel.fromJson(Map<String, dynamic> json) {
    return ProduitCulturel(
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      transcription: json['transcription'] ?? '',
      culturalProjectId: json['cultural_project_id'] is int
          ? json['cultural_project_id'] as int
          : int.tryParse(json['cultural_project_id'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "description": description,
      "transcription": transcription,
      "cultural_project_id": culturalProjectId,
    };
  }
}
