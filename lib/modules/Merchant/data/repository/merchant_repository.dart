
import '../../domain/model/merchant.dart';
import '../dto/merchant_dto.dart';
import '../mapper/merchant_mapper.dart';
import '../service/merchant_api_service.dart';

class MerchantRepository {
  final MerchantApiService apiService;

  MerchantRepository({
    required this.apiService,
  });

  Future<Merchant> register(
    MerchantRegistrationDto data,
  ) async {
    final response = await apiService.register(data);

    final dto = MerchantDto.fromJson(response);

    return MerchantMapper.toDomain(dto);
  }

  Future<Merchant> login(
    MerchantLoginDto data,
  ) async {
    final response = await apiService.login(data);

    final dto = MerchantDto.fromJson(response);

    return MerchantMapper.toDomain(dto);
  }

  Future<Merchant> getProfile() async {
  final response = await apiService.getProfile();

  final dto = MerchantDto.fromJson(response);

  return MerchantMapper.toDomain(dto);
}

Future<Merchant> updateProfile(
  Map<String, dynamic> data,
) async {
  final response = await apiService.updateProfile(data);

  final dto = MerchantDto.fromJson(response);

  return MerchantMapper.toDomain(dto);
}
}
