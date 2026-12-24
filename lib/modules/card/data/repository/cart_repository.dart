import 'package:bizsoft_frontend_framework/modules/card/data/mapper/cart_mapper.dart';

import '../../domain/model/cart_item.dart';
import '../dto/cart_request_dto.dart';
import '../dto/cart_update_request_dto.dart';
import '../dto/cart_response_dto.dart';
import '../service/cart_api_service.dart';

class CartRepository {
  const CartRepository(this._apiService);

  final CartApiService _apiService;

  Future<List<dynamic>> getCartItems() async {
    final response = await _apiService.getCartItems();

    final data =
        response['results'] ??
        response['data'] ??
        response['items'] ??
        response['value'];

    if (data is! List) {
      throw const FormatException('Invalid cart response format.');
    }

    final dtos = data
        .whereType<Map>()
        .map(
          (json) => CartResponseDto.fromJson(Map<String, dynamic>.from(json)),
        )
        .toList();

    return dtos.map((dto) => CartItemMapper.toModel(dto)).toList();
  }

  Future<void> addToCart(CartRequestDto dto) async {
    await _apiService.addToCart(dto);
  }

  Future<void> updateQuantity(int itemId, CartUpdateRequestDto dto) async {
    await _apiService.updateQuantity(itemId, dto);
  }

  Future<void> removeItem(int itemId) async {
    await _apiService.removeItem(itemId);
  }
}
