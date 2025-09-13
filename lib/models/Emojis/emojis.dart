import 'package:html_unescape/html_unescape.dart';

class EmojiModel {
  final int id;
  final String icon;
  final String name;
  final String description;

  EmojiModel({
    required this.id,
    required this.icon,
    required this.name,
    required this.description,
  });

  factory EmojiModel.fromJson(Map<String, dynamic> json) {
    final unescape = HtmlUnescape();
    return EmojiModel(
      id: json['id'] ?? 0,
      icon: unescape.convert(json['icon'] ?? ''),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'icon': icon,
      'name': name,
      'description': description,
    };
  }
}
