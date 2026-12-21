import '../../domain/model/user.dart';
import '../dto/user_update_request.dart';
import '../mapper/user_mapper.dart';
import '../service/user_api_service.dart';

class UserRepository {
  final UserApiService apiService;

  UserRepository({
    required this.apiService,
  });

  Future<User> getProfile() async {
    final dto = await apiService.getProfile();
    return UserMapper.toDomain(dto);
  }

  Future<User> updateProfile(
    UserUpdateRequest request,
  ) async {
    final dto = await apiService.updateProfile(request);
    return UserMapper.toDomain(dto);
  }
}