class UserCreateRequest {
  final String username;
  final String email;
  final String password;
  final String fullName;
  final String phone;
  final String address;

  const UserCreateRequest({
    required this.username,
    required this.email,
    required this.password,
    required this.fullName,
    this.phone = '',
    this.address = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'password': password,
      'full_name': fullName,
      'phone': phone,
      'address': address,
    };
  }
}