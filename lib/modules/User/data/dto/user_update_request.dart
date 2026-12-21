class UserUpdateRequest {
  final String? fullName;
  final String? phone;
  final String? address;

  const UserUpdateRequest({
    this.fullName,
    this.phone,
    this.address,
  });

  Map<String, dynamic> toJson() {
    return {
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (address != null) 'address': address,
    };
  }
}