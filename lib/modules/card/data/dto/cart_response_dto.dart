class CartResponseDto {
  const CartResponseDto({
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

  factory CartResponseDto.fromJson(Map<String, dynamic> json) {
    return CartResponseDto(
      id: int.parse(json['id'].toString()),
      cartId: int.parse(json['cart_id'].toString()),
      shopId: int.parse(json['shop_id'].toString()),
      shopName: json['shop_name']?.toString() ?? '',
      productId: int.parse(json['product_id'].toString()),
      productName: json['product_name']?.toString() ?? '',
      price: double.parse(json['price'].toString()),
      quantity: int.parse(json['quantity'].toString()),
      imageUrl: json['product_img']?.toString(),
    );
  }
}
