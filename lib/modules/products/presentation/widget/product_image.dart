import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final image = imageUrl?.trim();

    if (image == null || image.isEmpty) {
      return const Center(
        child: Icon(Icons.image_not_supported_outlined, size: 45),
      );
    }

    final url = Uri.parse('http://127.0.0.1:8000/').resolve(image).toString();

    return Image.network(
      url,
      width: double.infinity,
      height: 140,
      fit: BoxFit.contain,

      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return const Center(child: CircularProgressIndicator());
      },

      errorBuilder: (context, error, stackTrace) {
        debugPrint('Image URL: $url');
        debugPrint('Image Error: $error');

        return const Center(child: Icon(Icons.broken_image_outlined, size: 45));
      },
    );
  }
}
