import '../../domain/model/user.dart';
import '../dto/user_dto.dart';

class UserMapper {
  static User toDomain(UserDto dto) {
    return User(
      id: dto.id,
      username: dto.username,
      email: dto.email,
      fullName: dto.fullName,
      phone: dto.phone,
      address: dto.address,
      role: dto.role,
      dateJoined: dto.dateJoined,
    );
  }
}