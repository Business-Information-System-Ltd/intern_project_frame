import '../../domain/model/user.dart';
import '../dto/user_create_request.dart';
import '../dto/user_update_request.dart';
import '../mapper/user_mapper.dart';
import '../service/user_api_service.dart';

class UserRepository {
  final UserApiService apiService;

  UserRepository(this.apiService);

  Future<User> register(UserCreateRequest request) async {
    final dto = await apiService.register(request);
    return UserMapper.toDomain(dto);
  }

  Future<User> getProfile() async {
    final dto = await apiService.getProfile();
    return UserMapper.toDomain(dto);
  }

  Future<User> updateProfile(UserUpdateRequest request) async {
    final dto = await apiService.updateProfile(request);
    return UserMapper.toDomain(dto);
  }
}