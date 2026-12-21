class User {
  final int id;
  final String username;
  final String email;
  final String fullName;
  final String phone;
  final String address;
  final String? role;
  final DateTime? dateJoined;

  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.address,
    this.role,
    this.dateJoined,
  });
}