import 'package:flutter/material.dart';

class ProductFilter extends StatelessWidget {
  const ProductFilter({
    super.key,
    required this.categories,
    required this.brands,
    required this.selectedCategory,
    required this.selectedBrand,
    required this.selectedAvailability,
    required this.onSearchChanged,
    required this.onCategoryChanged,
    required this.onBrandChanged,
    required this.onAvailabilityChanged,
  });

  final List<String> categories;
  final List<String> brands;

  final String selectedCategory;
  final String selectedBrand;
  final String selectedAvailability;

  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onBrandChanged;
  final ValueChanged<String> onAvailabilityChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,

      children: [
        SizedBox(
          width: 280,
          child: TextField(
            onChanged: onSearchChanged,
            decoration: const InputDecoration(
              hintText: 'Search products...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),

        _buildDropdown(selectedCategory, [
          'All Categories',
          ...categories,
        ], onCategoryChanged),

        _buildDropdown(selectedBrand, [
          'All Brands',
          ...brands,
        ], onBrandChanged),

        _buildDropdown(selectedAvailability, [
          'All Availability',
          'In Stock',
          'Out of Stock',
        ], onAvailabilityChanged),
      ],
    );
  }

  Widget _buildDropdown(
    String value,
    List<String> items,
    ValueChanged<String> onChanged,
  ) {
    final options = items.toSet().toList();

    return SizedBox(
      width: 170,
      child: DropdownButtonFormField<String>(
        value: options.contains(value) ? value : options.first,

        isExpanded: true,

        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          isDense: true,
        ),

        items: options.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item, overflow: TextOverflow.ellipsis),
          );
        }).toList(),

        onChanged: (value) {
          if (value != null) {
            onChanged(value);
          }
        },
      ),
    );
  }
}
