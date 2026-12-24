import '../../../../core/api/bs_api_client.dart';
import '../../../../core/api/bs_crud_api_service.dart';

import '../dto/cart_request_dto.dart';
import '../dto/cart_update_request_dto.dart';

class CartApiService {
  CartApiService(BsApiClient client)
    : _crud = BsCrudApiService(client: client, basePath: '/shopping-carts/');

  final BsCrudApiService _crud;

  // Get Cart Items
  Future<Map<String, dynamic>> getCartItems() {
    return _crud.list();
  }

  // Add Product to Cart
  Future<Map<String, dynamic>> addToCart(CartRequestDto dto) {
    return _crud.create(dto.toJson());
  }

  // Update Cart Item Quantity
  Future<Map<String, dynamic>> updateQuantity(
    int itemId,
    CartUpdateRequestDto dto,
  ) {
    return _crud.update(itemId, dto.toJson());
  }

  // Remove Cart Item
  Future<void> removeItem(int itemId) async {
    await _crud.delete(itemId);
  }
}
