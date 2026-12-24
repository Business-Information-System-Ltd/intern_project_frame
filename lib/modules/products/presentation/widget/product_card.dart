import 'package:bizsoft_frontend_framework/modules/products/presentation/widget/product_image.dart';
import 'package:flutter/material.dart';

import '../../domain/model/product.dart';

class ProductCard extends StatelessWidget {
  final VoidCallback? onTap;

  const ProductCard({super.key, required this.product, this.onTap});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: theme.dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              Container(
                height: 140,
                width: double.infinity,
                color: theme.colorScheme.surfaceContainerLow,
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
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
