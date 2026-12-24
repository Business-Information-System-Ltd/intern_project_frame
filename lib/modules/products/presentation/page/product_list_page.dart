import 'package:bizsoft_frontend_framework/modules/products/presentation/page/product_detail_page.dart';
import 'package:bizsoft_frontend_framework/modules/products/presentation/widget/product_card.dart';
import 'package:bizsoft_frontend_framework/modules/products/presentation/widget/product_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/layout/bs_page.dart';
import '../../domain/model/product.dart';
import '../provider/product_provider.dart';

class ProductListPage extends ConsumerStatefulWidget {
  const ProductListPage({super.key, this.onAddToCart});

  final Future<void> Function(Product, int)? onAddToCart;

  @override
  ConsumerState<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends ConsumerState<ProductListPage> {
  String search = '';
  String category = 'All Categories';
  String brand = 'All Brands';
  String availability = 'All Availability';

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productListProvider);

    return BsPage(
      title: 'Products',
      body: productAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),

        error: (error, stack) {
          debugPrint('Product Error: $error');
          debugPrintStack(stackTrace: stack);

          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Failed to load products'),

                const SizedBox(height: 8),

                Text(error.toString(), textAlign: TextAlign.center),

                const SizedBox(height: 12),

                OutlinedButton(
                  onPressed: () {
                    ref.invalidate(productListProvider);
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        },

        data: (products) {
          if (products.isEmpty) {
            return const Center(child: Text('No products available'));
          }

          final categories =
              products
                  .map((p) => p.categoryName)
                  .where((name) => name.isNotEmpty)
                  .toSet()
                  .toList()
                ..sort();

          final brands =
              products
                  .map((p) => p.brand)
                  .where((name) => name.isNotEmpty)
                  .toSet()
                  .toList()
                ..sort();

          final filteredProducts = products.where((p) {
            final matchSearch = p.name.toLowerCase().contains(
              search.toLowerCase(),
            );

            final matchCategory =
                category == 'All Categories' || p.categoryName == category;

            final matchBrand = brand == 'All Brands' || p.brand == brand;

            final matchStock =
                availability == 'All Availability' ||
                (availability == 'In Stock' && p.isInStock) ||
                (availability == 'Out of Stock' && !p.isInStock);

            return matchSearch && matchCategory && matchBrand && matchStock;
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductFilter(
                categories: categories,
                brands: brands,
                selectedCategory: category,
                selectedBrand: brand,
                selectedAvailability: availability,

                onSearchChanged: (value) {
                  setState(() => search = value);
                },

                onCategoryChanged: (value) {
                  setState(() => category = value);
                },

                onBrandChanged: (value) {
                  setState(() => brand = value);
                },

                onAvailabilityChanged: (value) {
                  setState(() => availability = value);
                },
              ),

              const SizedBox(height: 12),

              Text('Showing ${filteredProducts.length} products'),

              const SizedBox(height: 12),

              Expanded(
                child: filteredProducts.isEmpty
                    ? const Center(child: Text('No matching products'))
                    : GridView.builder(
                        itemCount: filteredProducts.length,

                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 300,
                              mainAxisExtent: 315,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),

                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];

                          // return ProductCard(
                          //   product: product,
                          //   onAddToCart: widget.onAddToCart == null
                          //       ? null
                          //       : () => widget.onAddToCart!(product),
                          // );

                          return ProductCard(
                            product: product,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProductDetailPage(
                                    product: product,
                                    allProducts: products,
                                    onAddToCart: widget.onAddToCart,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
