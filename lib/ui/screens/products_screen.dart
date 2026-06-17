import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/product.dart';
import '../../providers/data_providers.dart';
import '../../core/theme.dart';
import '../../core/localization.dart';

class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  void _showProductDialog(BuildContext context, WidgetRef ref, String lang, [Product? product]) {
    final nameController = TextEditingController(text: product?.name ?? '');
    final priceController = TextEditingController(text: product?.price.toString() ?? '');
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(product == null ? AppTranslations.translate('add_product', lang) : AppTranslations.translate('edit_product', lang)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: AppTranslations.translate('product_name', lang)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: AppTranslations.translate('price', lang)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppTranslations.translate('cancel', lang)),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final price = double.tryParse(priceController.text.trim()) ?? 0.0;
                
                if (name.isEmpty || price <= 0) return;
                
                final db = ref.read(databaseProvider);
                if (product == null) {
                  await db.createProduct(Product(name: name, price: price, aliases: name.toLowerCase()));
                } else {
                  await db.updateProduct(product.copyWith(name: name, price: price, aliases: name.toLowerCase()));
                }
                
                ref.invalidate(productsProvider);
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(AppTranslations.translate('save', lang)),
            ),
          ],
        );
      },
    );
  }

  void _deleteProduct(BuildContext context, WidgetRef ref, Product product) async {
    final db = ref.read(databaseProvider);
    await db.deleteProduct(product.id!);
    ref.invalidate(productsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('manage_products', lang)),
      ),
      body: productsAsync.when(
        data: (products) {
          if (products.isEmpty) {
            return Center(child: Text(AppTranslations.translate('no_products', lang)));
          }
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('₹${product.price.toStringAsFixed(2)} / unit'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showProductDialog(context, ref, lang, product),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteProduct(context, ref, product),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductDialog(context, ref, lang),
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
