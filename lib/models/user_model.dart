/// Roles supported by HostelSafe.
enum UserRole { student, warden }

/// Represents a registered Student or Warden user.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.roomNumber = '',
    this.hostelBlock = '',
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final String roomNumber;
  final String hostelBlock;

  bool get isWarden => role == UserRole.warden;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role.name,
      'roomNumber': roomNumber,
      'hostelBlock': hostelBlock,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      role: json['role'] == UserRole.warden.name
          ? UserRole.warden
          : UserRole.student,
      roomNumber: (json['roomNumber'] as String?) ?? '',
      hostelBlock: (json['hostelBlock'] as String?) ?? '',
    );
  }
}
