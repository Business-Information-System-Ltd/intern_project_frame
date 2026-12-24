import '../../domain/model/cart_item.dart';

class CartItemDto {
  const CartItemDto({
    required this.id,
    required this.cartId,
    required this.shopId,
    required this.shopName,
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    this.imageUrl,
  });

  final int id;
  final int cartId;
  final int shopId;
  final String shopName;
  final int productId;
  final String productName;
  final double price;
  final int quantity;
  final String? imageUrl;

  factory CartItemDto.fromJson(Map<String, dynamic> json) {
    return CartItemDto(
      id: json['id'] as int,
      cartId: json['cart_id'] as int,
      shopId: json['shop_id'] as int,
      shopName: json['shop_name']?.toString() ?? '',
      productId: json['product_id'] as int,
      productName: json['product_name']?.toString() ?? '',
      price: double.parse(json['price'].toString()),
      quantity: int.parse(json['quantity'].toString()),
      imageUrl: json['product_img']?.toString(),
    );
  }

  CartItem toModel() {
    return CartItem(
      id: id,
      cartId: cartId,
      shopId: shopId,
      shopName: shopName,
      productId: productId,
      productName: productName,
      price: price,
      quantity: quantity,
      imageUrl: imageUrl,
    );
  }
}
