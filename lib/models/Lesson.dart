// =================== User ===================
class User {
  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final DateTime dateJoined;

  User({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.dateJoined,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      dateJoined: json['date_joined'] != null
          ? DateTime.parse(json['date_joined'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'date_joined': dateJoined.toIso8601String(),
    };
  }
}

// =================== Role ===================
class Role {
  final int id;
  final String name;
  final String roleTypeLabel;

  Role({
    required this.id,
    required this.name,
    required this.roleTypeLabel,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      roleTypeLabel: json['role_type_label'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role_type_label': roleTypeLabel,
    };
  }
}

// =================== Level ===================
class Level {
  final int id;
  final String name;

  Level({required this.id, required this.name});

  factory Level.fromJson(Map<String, dynamic> json) {
    return Level(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

// =================== Account ===================
class Account {
  final int id;
  final User user;
  final Role role;
  final Level level;
  final String avatar;
  final bool isActive;
  final String phone;
  final String address;
  final String biography;

  Account({
    required this.id,
    required this.user,
    required this.role,
    required this.level,
    required this.avatar,
    required this.isActive,
    required this.phone,
    required this.address,
    required this.biography,
  });

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'] ?? 0,
      user: User.fromJson(json['user'] ?? {}),
      role: Role.fromJson(json['role'] ?? {}),
      level: Level.fromJson(json['level'] ?? {}),
      avatar: json['avatar'] ?? '',
      isActive: json['is_active'] ?? false,
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      biography: json['biography'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user.toJson(),
      'role': role.toJson(),
      'level': level.toJson(),
      'avatar': avatar,
      'is_active': isActive,
      'phone': phone,
      'address': address,
      'biography': biography,
    };
  }
}

// =================== SubscriptionDetail ===================
class SubscriptionDetail {
  final int id;
  final Account account;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final int level;
  final String reference;

  SubscriptionDetail({
    required this.id,
    required this.account,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.level,
    required this.reference,
  });

  factory SubscriptionDetail.fromJson(Map<String, dynamic> json) {
    return SubscriptionDetail(
      id: json['id'] ?? 0,
      account: Account.fromJson(json['account'] ?? {}),
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'])
          : DateTime.now(),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'])
          : DateTime.now(),
      isActive: json['is_active'] ?? false,
      level: json['level'] ?? 0,
      reference: json['reference'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'account': account.toJson(),
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'is_active': isActive,
      'level': level,
      'reference': reference,
    };
  }
}

// =================== Lesson ===================
class Lesson {
  final List<String> tags;
  final String name;
  final String description;
  final String transcription;
  final int languageId;
  final int lessonTypeId;
  final int moduleId;

  Lesson({
    required this.tags,
    required this.name,
    required this.description,
    required this.transcription,
    required this.languageId,
    required this.lessonTypeId,
    required this.moduleId,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      transcription: json['transcription'] ?? '',
      languageId: json['language_id'] ?? 0,
      lessonTypeId: json['lesson_type_id'] ?? 0,
      moduleId: json['module_id'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tags': tags,
      'name': name,
      'description': description,
      'transcription': transcription,
      'language_id': languageId,
      'lesson_type_id': lessonTypeId,
      'module_id': moduleId,
    };
  }
}

// =================== Module ===================
class Module {
  final String name;
  final String description;
  final int trimester;
  final int levelId;
  final int subjectId;

  Module({
    required this.name,
    required this.description,
    required this.trimester,
    required this.levelId,
    required this.subjectId,
  });

  factory Module.fromJson(Map<String, dynamic> json) {
    return Module(
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      trimester: json['trimester'] ?? 0,
      levelId: json['level_id'] ?? 0,
      subjectId: json['subject_id'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'trimester': trimester,
      'level_id': levelId,
      'subject_id': subjectId,
    };
  }
}
