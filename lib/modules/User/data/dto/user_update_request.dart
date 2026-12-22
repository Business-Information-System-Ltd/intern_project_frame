class UserUpdateRequest {
  final String? fullName;
  final String? phone;
  final String? address;
  final String? email;

  const UserUpdateRequest({
    this.fullName,
    this.phone,
    this.address,
    this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      if (fullName != null) 'full_name': fullName,
      if(email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (address != null) 'address': address,
    };
  }
}