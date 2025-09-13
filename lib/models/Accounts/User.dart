class User {
  final int? id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final DateTime dateJoined;

  User({
    this.id,
    this.username = '',
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    DateTime? dateJoined,
  }) : dateJoined = dateJoined ?? DateTime.now();

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    username: json['username'] ?? '',
    firstName: json['first_name'] ?? '',
    lastName: json['last_name'] ?? '',
    email: json['email'] ?? '',
    dateJoined: DateTime.tryParse(json['date_joined'] ?? '') ??
        DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'date_joined': dateJoined.toIso8601String(),
  };

  factory User.empty() => User(
    id: null,
    username: '',
    firstName: '',
    lastName: '',
    email: '',
    dateJoined: DateTime.now(),
  );
}
