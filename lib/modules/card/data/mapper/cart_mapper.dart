import '../dto/cart_response_dto.dart';
import '../../domain/model/cart_item.dart';

class CartItemMapper {
  static CartItem toModel(CartResponseDto dto) {
    return CartItem(
      id: dto.id,
      cartId: dto.cartId,
      shopId: dto.shopId,
      shopName: dto.shopName,
      productId: dto.productId,
      productName: dto.productName,
      price: dto.price,
      quantity: dto.quantity,
      imageUrl: dto.imageUrl,
    );
  }
}
