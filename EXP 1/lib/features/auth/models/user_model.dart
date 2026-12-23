/// Authorized user roles in SEWORA.
enum UserRole {
  customer('customer'),
  tailor('tailor');

  const UserRole(this.value);
  final String value;

  static UserRole fromString(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'tailor':
        return UserRole.tailor;
      case 'customer':
      default:
        return UserRole.customer;
    }
  }
}

/// Authenticated user profile returned by the SEWORA backend.
class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      role: UserRole.fromString(json['role']?.toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'role': role.value,
    };
  }
}

/// Result payload from login or registration.
class AuthResponse {
  const AuthResponse({
    required this.token,
    required this.user,
    required this.message,
  });

  final String token;
  final UserModel user;
  final String message;
}
