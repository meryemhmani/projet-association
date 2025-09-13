class Permission {
  final int? id;
  final String name;

  Permission({
    this.id,
    this.name = '',
  });

  factory Permission.fromJson(Map<String, dynamic> json) => Permission(
    id: json['id'],
    name: json['name'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };

  factory Permission.empty() => Permission(
    id: null,
    name: '',
  );
}
