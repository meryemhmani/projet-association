class TypeProjetCulturel {
  int culturalProjectTypeId;
  String name;
  String description;

  TypeProjetCulturel({
    required this.culturalProjectTypeId,
    required this.name,
    required this.description,
  });

  factory TypeProjetCulturel.fromJson(Map<String, dynamic> json) {
    return TypeProjetCulturel(
      culturalProjectTypeId: json['culturalProjectTypeId'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "culturalProjectTypeId": culturalProjectTypeId,
      "name": name,
      "description": description,
    };
  }
}
