class TypeParticipation {
  String name;
  String description;

  TypeParticipation({
    required this.name,
    required this.description,
  });

  factory TypeParticipation.fromJson(Map<String, dynamic> json) {
    return TypeParticipation(
      name: json['name'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "description": description,
    };
  }
}
