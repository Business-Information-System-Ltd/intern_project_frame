
class MerchantRegistrationDto {
  final String username;
  final String email;
  final String password;
  final String fullName;
  final String phone;
  final String address;

  final String shopName;
  final String shopDescription;
  final String shopPhone;
  final String shopAddress;
  final String walletPhone;

  const MerchantRegistrationDto({
    required this.username,
    required this.email,
    required this.password,
    required this.fullName,
    required this.phone,
    required this.address,
    required this.shopName,
    required this.shopDescription,
    required this.shopPhone,
    required this.shopAddress,
    required this.walletPhone,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'password': password,
      'full_name': fullName,
      'phone': phone,
      'address': address,
      'shop_name': shopName,
      'shop_description': shopDescription,
      'shop_phone': shopPhone,
      'shop_address': shopAddress,
      'wallet_phone': walletPhone,
    };
  }
}

class MerchantLoginDto {
  final String email;
  final String password;

  const MerchantLoginDto({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }
}

class MerchantDto {
  final int? userId;
  final String? username;
  final String email;
  final String fullName;
  final String phone;
  final String address;
  final String role;

  final int? shopId;
  final String shopName;
  final String shopDescription;
  final String shopPhone;
  final String shopAddress;
  final String walletPhone;
  final String shopStatus;

  final String? token;

  const MerchantDto({
    this.userId,
    this.username,
    this.email = '',
    this.fullName = '',
    this.phone = '',
    this.address = '',
    this.role = 'merchant',
    this.shopId,
    this.shopName = '',
    this.shopDescription = '',
    this.shopPhone = '',
    this.shopAddress = '',
    this.walletPhone = '',
    this.shopStatus = 'pending',
    this.token,
  });

  factory MerchantDto.fromJson(Map<String, dynamic> json) {
    // Login response contains nested merchant and shop objects.
    // Registration response also contains nested merchant and shop.
    // Profile response contains flattened fields.
    final merchantData = json['merchant'] is Map
        ? Map<String, dynamic>.from(json['merchant'])
        : json;

    final shopData = json['shop'] is Map
        ? Map<String, dynamic>.from(json['shop'])
        : json;

    return MerchantDto(
      userId: _toInt(merchantData['user_id']),
      username: merchantData['username']?.toString(),
      email: merchantData['email']?.toString() ?? '',
      fullName: merchantData['full_name']?.toString() ?? '',
      phone: merchantData['phone']?.toString() ?? '',
      address: merchantData['address']?.toString() ?? '',
      role: merchantData['role']?.toString() ?? 'merchant',

      shopId: _toInt(
        shopData['shop_id'] ?? json['shop_id'],
      ),
      shopName: shopData['shop_name']?.toString() ?? '',
      shopDescription:
          shopData['shop_description']?.toString() ?? '',
      shopPhone: shopData['phone']?.toString() ??
          shopData['shop_phone']?.toString() ??
          '',
      shopAddress: shopData['address']?.toString() ??
          shopData['shop_address']?.toString() ??
          '',
      walletPhone: shopData['wallet_phone']?.toString() ?? '',
      shopStatus: shopData['status']?.toString() ??
          shopData['shop_status']?.toString() ??
          'pending',

      token: json['token']?.toString(),
    );
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }
}
