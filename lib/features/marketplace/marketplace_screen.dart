import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/models/product_model.dart';
import 'package:mykywa_mobile/repositories/product_repository.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

class MarketplaceScreen extends StatelessWidget {
  const MarketplaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Marketplace', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.add_business), onPressed: () {}),
        ],
      ),
      body: StreamBuilder<List<ProductModel>>(
        stream: ProductRepository().getGlobalFeed(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: MykywaColors.primaryYellow,
                strokeWidth: 2.5,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cloud_off_outlined, size: 56, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      'No se pudo cargar los productos',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: MykywaColors.greyText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Intenta de nuevo más tarde',
                      style: GoogleFonts.inter(fontSize: 13, color: MykywaColors.greyText),
                    ),
                  ],
                ),
              ),
            );
          }

          final products = snapshot.data ?? [];

          if (products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.storefront_outlined, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'No hay productos aún',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: MykywaColors.greyText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '¡Sé el primero en publicar un producto!',
                    style: GoogleFonts.inter(fontSize: 13, color: MykywaColors.greyText),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      product.imageUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.shopping_bag),
                    ),
                  ),
                  title: Text(product.name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                  subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
