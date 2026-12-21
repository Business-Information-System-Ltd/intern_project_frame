class UserDto {
  final int id;
  final String username;
  final String email;
  final String fullName;
  final String phone;
  final String address;
  final String? role;
  final DateTime? dateJoined;

  const UserDto({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.address,
    this.role,
    this.dateJoined,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      role: json['role'] as String?,
      dateJoined: DateTime.tryParse(
        json['date_joined']?.toString() ?? '',
      ),
    );
  }
}