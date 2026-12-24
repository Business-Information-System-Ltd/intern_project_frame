
import '../../domain/model/merchant.dart';
import '../dto/merchant_dto.dart';

class MerchantMapper {
  static Merchant toDomain(MerchantDto dto) {
    return Merchant(
      userId: dto.userId,
      username: dto.username,
      email: dto.email,
      fullName: dto.fullName,
      phone: dto.phone,
      address: dto.address,
      role: dto.role,
      shopId: dto.shopId,
      shopName: dto.shopName,
      shopDescription: dto.shopDescription,
      shopPhone: dto.shopPhone,
      shopAddress: dto.shopAddress,
      walletPhone: dto.walletPhone,
      shopStatus: dto.shopStatus,
      token: dto.token,
    );
  }
}
