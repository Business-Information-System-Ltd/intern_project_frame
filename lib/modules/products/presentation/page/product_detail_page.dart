import 'package:flutter/material.dart';

import '../../../../shared/layout/bs_page.dart';
import '../../domain/model/product.dart';
import '../widget/product_image.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({
    super.key,
    required this.product,
    required this.allProducts,
    this.onAddToCart,
  });

  final Product product;
  final List<Product> allProducts;
  final Future<void> Function(Product, int)? onAddToCart;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int quantity = 1;
  bool isAdding = false;

  double get productPrice {
    return double.tryParse(widget.product.price.replaceAll(',', '')) ?? 0;
  }

  double get subtotal => productPrice * quantity;

  String get availableStock {
    final stock = widget.product.availableQuantity;
    return stock == stock.truncateToDouble()
        ? stock.toInt().toString()
        : stock.toString();
  }

  void increaseQuantity() {
    if (quantity < widget.product.availableQuantity.floor()) {
      setState(() => quantity++);
    }
  }

  void decreaseQuantity() {
    if (quantity > 1) {
      setState(() => quantity--);
    }
  }

  Future<void> handleAddToCart() async {
    if (!widget.product.isInStock || isAdding) return;

    if (quantity > widget.product.availableQuantity) return;

    if (widget.onAddToCart == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add to Cart service is not connected yet'),
        ),
      );
      return;
    }

    setState(() => isAdding = true);

    try {
      await widget.onAddToCart!(widget.product, quantity);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added to cart successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to add to cart: $e')));
    } finally {
      if (mounted) {
        setState(() => isAdding = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Show products from the same shop only.
    final relatedProducts = widget.allProducts.where((p) {
      if (p.id == widget.product.id) return false;

      if (widget.product.shopId != null) {
        return p.shopId == widget.product.shopId;
      }

      return p.shopName == widget.product.shopName;
    }).toList();

    return BsPage(
      title: 'Product Details',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Breadcrumb
            Row(
              children: [
                Text(
                  'Products',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.chevron_right, size: 16),
                ),
                Text('Product Details', style: theme.textTheme.bodySmall),
              ],
            ),

            const SizedBox(height: 20),

            // Main Product Information
            Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: theme.dividerColor),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 650;

                    final imageSection = Container(
                      height: 330,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: ProductImage(imageUrl: widget.product.imageUrl),
                    );

                    final infoSection = _buildProductInfo(theme);

                    if (isWide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: imageSection),
                          const SizedBox(width: 32),
                          Expanded(flex: 6, child: infoSection),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        imageSection,
                        const SizedBox(height: 24),
                        infoSection,
                      ],
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Product Description
            _buildSection(
              theme,
              title: 'Product Description',
              child: Text(
                widget.product.description?.isNotEmpty == true
                    ? widget.product.description!
                    : 'No product description available.',
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
              ),
            ),

            const SizedBox(height: 20),

            // Product Specifications
            _buildSection(
              theme,
              title: 'Product Specifications',
              child: Column(
                children: [
                  _specification('Brand', widget.product.brand),
                  _specification('Category', widget.product.categoryName),
                  _specification('Model', widget.product.model ?? '-'),
                  _specification('Warranty', widget.product.warranty ?? '-'),
                  _specification('Available Quantity', availableStock),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // More from This Shop
            _buildSection(
              theme,
              title: 'More from This Shop',
              child: relatedProducts.isEmpty
                  ? const Text('No other products available.')
                  : Column(
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('View All Products'),
                          ),
                        ),
                        SizedBox(
                          height: 245,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: relatedProducts.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final item = relatedProducts[index];

                              return SizedBox(
                                width: 190,
                                child: _relatedProductCard(item, theme),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductInfo(ThemeData theme) {
    final product = widget.product;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.brand.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          product.name,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            const Icon(Icons.storefront_outlined, size: 18),
            const SizedBox(width: 8),
            Text(product.shopName),
          ],
        ),

        const SizedBox(height: 16),

        Text(
          '${product.price} MMK',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Icon(
              product.isInStock ? Icons.check_circle : Icons.cancel,
              size: 17,
              color: product.isInStock ? Colors.green : theme.colorScheme.error,
            ),
            const SizedBox(width: 6),
            Text(
              product.isInStock
                  ? 'In Stock · $availableStock available'
                  : 'Out of Stock',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),

        const Divider(height: 28),

        _detailRow('Category', product.categoryName),
        _detailRow('Model', product.model ?? '-'),
        _detailRow('Warranty', product.warranty ?? '-'),

        const SizedBox(height: 18),

        Text(
          'Quantity',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        Row(
          children: [
            _quantityButton(
              icon: Icons.remove,
              onPressed: quantity > 1 ? decreaseQuantity : null,
            ),
            Container(
              width: 55,
              alignment: Alignment.center,
              child: Text('$quantity', style: theme.textTheme.titleMedium),
            ),
            _quantityButton(
              icon: Icons.add,
              onPressed: quantity < product.availableQuantity.floor()
                  ? increaseQuantity
                  : null,
            ),
          ],
        ),

        const SizedBox(height: 18),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Subtotal',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              '${subtotal.toStringAsFixed(0)} MMK',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        SizedBox(
          width: double.infinity,
          height: 46,
          child: FilledButton.icon(
            onPressed: product.isInStock && !isAdding ? handleAddToCart : null,
            icon: isAdding
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add_shopping_cart, size: 19),
            label: Text(isAdding ? 'Adding...' : 'Add to Cart'),
          ),
        ),
      ],
    );
  }

  Widget _buildSection(
    ThemeData theme, {
    required String title,
    required Widget child,
  }) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: theme.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _specification(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return IconButton.outlined(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _relatedProductCard(Product product, ThemeData theme) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: theme.dividerColor),
      ),
      child: InkWell(
        onTap: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailPage(
                product: product,
                allProducts: widget.allProducts,
                onAddToCart: widget.onAddToCart,
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: theme.colorScheme.surfaceContainerLow,
                padding: const EdgeInsets.all(10),
                child: ProductImage(imageUrl: product.imageUrl),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${product.price} MMK',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'View Details →',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
