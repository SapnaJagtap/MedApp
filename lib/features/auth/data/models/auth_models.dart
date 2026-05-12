// lib/features/auth/data/models/auth_models.dart

class LoginRequest {
  final String username;
  final String password;
  LoginRequest({required this.username, required this.password});
  Map<String, dynamic> toJson() => {'username': username, 'password': password};
}

class RegisterRequest {
  final String username;
  final String password;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? role;
  RegisterRequest({
    required this.username,
    required this.password,
    required this.email,
    this.firstName,
    this.lastName,
    this.role,
  });
  Map<String, dynamic> toJson() => {
    'username': username,
    'password': password,
    'email': email,
    if (firstName != null) 'firstName': firstName,
    if (lastName != null) 'lastName': lastName,
    if (role != null) 'role': role,
  };
}

class AuthResponse {
  final String token;
  final String tokenType;
  final String username;
  final String role;
  final int? userId;

  AuthResponse({
    required this.token,
    required this.tokenType,
    required this.username,
    required this.role,
    this.userId,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
    token: json['token'] ?? json['accessToken'] ?? '',
    tokenType: json['tokenType'] ?? 'Bearer',
    username: json['username'] ?? '',
    role: json['role'] ?? '',
    userId: json['userId'] ?? json['id'],
  );
}

class UserProfile {
  final int? id;
  final String username;
  final String email;
  final String role;
  final String? firstName;
  final String? lastName;

  UserProfile({
    this.id,
    required this.username,
    required this.email,
    required this.role,
    this.firstName,
    this.lastName,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'],
    username: json['username'] ?? '',
    email: json['email'] ?? '',
    role: json['role'] ?? '',
    firstName: json['firstName'],
    lastName: json['lastName'],
  );

  String get displayName {
    if (firstName != null && lastName != null) return '$firstName $lastName';
    if (firstName != null) return firstName!;
    return username;
  }
}
