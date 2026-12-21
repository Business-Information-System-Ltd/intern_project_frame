import 'package:bizsoft_frontend_framework/modules/User/data/dto/user_create_request.dart';
import 'package:bizsoft_frontend_framework/modules/User/data/dto/user_dto.dart';
import 'package:bizsoft_frontend_framework/modules/User/data/dto/user_update_request.dart';

abstract class UserApiService {
  Future<UserDto> register(UserCreateRequest request);

  Future<UserDto> getProfile();

  Future<UserDto> updateProfile(UserUpdateRequest request);
}