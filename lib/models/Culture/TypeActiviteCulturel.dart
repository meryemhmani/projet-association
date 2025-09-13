class TypeActiviteCulturel {
  int culturalActivityTypeId;
  String name;
  String description;

  TypeActiviteCulturel({
    required this.culturalActivityTypeId,
    required this.name,
    required this.description,
  });

  factory TypeActiviteCulturel.fromJson(Map<String, dynamic> json) {
    return TypeActiviteCulturel(
      culturalActivityTypeId: json['culturalActivityTypeId'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "culturalActivityTypeId": culturalActivityTypeId,
      "name": name,
      "description": description,
    };
  }
}
