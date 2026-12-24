
class Merchant {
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

  const Merchant({
    this.userId,
    this.username,
    required this.email,
    required this.fullName,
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

  bool get isApproved => shopStatus == 'approved';

  bool get isPending => shopStatus == 'pending';

  bool get isSuspended => shopStatus == 'suspended';

  bool get canAccessShopFeatures =>
      role == 'merchant' && isApproved;
}
