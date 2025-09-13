class ReportageType {
  final int ReportageTypeid;
  final String name;
  final String description;


  ReportageType({
    required this.ReportageTypeid,
    required this.name,
    required this.description,

  });

  factory ReportageType.fromJson(Map<String, dynamic> json) {
    return ReportageType(
      ReportageTypeid: json['ReportageTypeid'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',

    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ReportageTypeid' : ReportageTypeid,
      'name': name,
      'description': description,

    };
  }
}
