import 'Permission.dart';

class Role {
  final int? id;
  final String name;
  final int roleType;
  final String roleTypeLabel;
  final bool isProtected;
  final List<Permission> permissions;

  Role({
    this.id,
    this.name = '',
    this.roleType = 0,
    this.roleTypeLabel = '',
    this.isProtected = false,
    List<Permission>? permissions,
  }) : permissions = permissions ?? [];

  factory Role.fromJson(Map<String, dynamic> json) => Role(
    id: json['id'],
    name: json['name'] ?? '',
    roleType: json['role_type'] ?? 0,
    roleTypeLabel: json['role_type_label'] ?? '',
    isProtected: json['is_protected'] ?? false,
    permissions: (json['permissions'] as List<dynamic>?)
        ?.map((e) => Permission.fromJson(e))
        .toList() ??
        [],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role_type': roleType,
    'role_type_label': roleTypeLabel,
    'is_protected': isProtected,
    'permissions': permissions.map((e) => e.toJson()).toList(),
  };

  factory Role.empty() => Role(
    id: null,
    name: '',
    roleType: 0,
    roleTypeLabel: '',
    isProtected: false,
    permissions: [],
  );
}
