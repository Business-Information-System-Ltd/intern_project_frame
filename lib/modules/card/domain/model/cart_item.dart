class CartItem {
  const CartItem({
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

  double get subtotal => price * quantity;
}
