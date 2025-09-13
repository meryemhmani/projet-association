import 'package:html_unescape/html_unescape.dart';

class NotificationModel {
  final int id;
  final String note;
  final int accountId;
  bool? read;

  NotificationModel({
    required this.id,
    required this.note,
    required this.accountId,
    this.read,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final unescape = HtmlUnescape();
    return NotificationModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      note: unescape.convert(json['note'] ?? ''),
      accountId: json['accountId'] is int
          ? json['accountId']
          : int.tryParse(json['accountId'].toString()) ?? 0,
      read: json['read'] != null ? json['read'] as bool : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'note': note, 'accountId': accountId, 'read': read};
  }
}
