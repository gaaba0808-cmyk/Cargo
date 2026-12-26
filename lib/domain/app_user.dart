enum UserRole { customer, admin }

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
  });

  final int id;
  final String name;
  final String phone;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;
}
