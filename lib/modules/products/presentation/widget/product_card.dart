import 'package:bizsoft_frontend_framework/modules/products/presentation/widget/product_image.dart';
import 'package:flutter/material.dart';

import '../../domain/model/product.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onAddToCart});

  final Product product;
  final VoidCallback? onAddToCart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final image = product.imageUrl;

    final imageUrl = image == null || image.isEmpty
        ? null
        : Uri.parse('http://127.0.0.1:8000/').resolve(image).toString();

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: theme.dividerColor),
      ),

      child: Padding(
        padding: const EdgeInsets.all(12),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Container(
              height: 140,
              width: double.infinity,
              color: Theme.of(context).colorScheme.surfaceContainerLow,

              child: ProductImage(imageUrl: product.imageUrl),
            ),

            const SizedBox(height: 10),

            // Brand and Availability
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.brand.toUpperCase(),
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),

                Text(
                  product.isInStock ? 'In Stock' : 'Out of Stock',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: product.isInStock
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Product Name
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 4),

            // Shop Name
            Text(
              product.shopName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),

            const SizedBox(height: 8),

            // Product Price
            Text(
              '${product.price} MMK',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),

            const Spacer(),

            // Add to Cart
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: product.isInStock ? onAddToCart : null,

                icon: const Icon(Icons.shopping_cart_outlined, size: 16),

                label: Text(product.isInStock ? 'Add to Cart' : 'Out of Stock'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
