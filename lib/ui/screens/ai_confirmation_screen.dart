import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/data_providers.dart';
import '../../core/localization.dart';
import '../../models/customer.dart';
import '../../models/ledger_entry.dart';
import '../../models/ledger_item.dart';
import '../../models/product.dart';

class AiConfirmationScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> parsedData;

  const AiConfirmationScreen({super.key, required this.parsedData});

  @override
  ConsumerState<AiConfirmationScreen> createState() => _AiConfirmationScreenState();
}

class _AiConfirmationScreenState extends ConsumerState<AiConfirmationScreen> {
  bool _isSaving = false;

  Future<void> _saveEntry() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final db = ref.read(databaseProvider);
      
      // 1. Find or create customer
      final customerName = widget.parsedData['customerName'] as String;
      final customers = await db.getAllCustomers();
      
      Customer? customer;
      try {
        customer = customers.firstWhere((c) => c.name.toLowerCase() == customerName.toLowerCase());
      } catch (_) {
        // Customer not found, create new
        customer = await db.createCustomer(Customer(name: customerName, phone: ''));
      }

      // 2. Prepare Ledger Entry
      final totalAmount = (widget.parsedData['totalAmount'] as num).toDouble();
      final paymentType = widget.parsedData['paymentType'] as String;
      
      final entry = LedgerEntry(
        customerId: customer.id!,
        totalAmount: totalAmount,
        paymentType: paymentType,
      );

      // 3. Prepare Ledger Items and auto-create new products
      final itemsList = widget.parsedData['items'] as List<dynamic>;
      final products = await db.getAllProducts();
      final List<LedgerItem> ledgerItems = [];

      for (var item in itemsList) {
        final productName = item['productName'] as String;
        final unitPrice = (item['unitPrice'] as num).toDouble();

        // Find or create product
        try {
          products.firstWhere((p) => p.name.toLowerCase() == productName.toLowerCase());
        } catch (_) {
          final newProduct = Product(name: productName, price: unitPrice > 0 ? unitPrice : 0);
          await db.createProduct(newProduct);
          products.add(newProduct); 
        }

        ledgerItems.add(
          LedgerItem(
            entryId: 0, 
            productName: productName,
            quantity: (item['quantity'] as num).toInt(),
            unitPrice: unitPrice,
            totalPrice: (item['totalPrice'] as num).toDouble(),
          )
        );
      }

      // 4. Save
      await db.createLedgerEntry(entry, ledgerItems);
      
      // Refresh providers
      ref.invalidate(customersProvider);
      ref.invalidate(productsProvider);
      ref.invalidate(reportSummaryProvider);
      ref.invalidate(customerEntriesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Entry saved successfully!')),
        );
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final customerName = widget.parsedData['customerName'] ?? 'Unknown';
    final totalAmount = widget.parsedData['totalAmount'] ?? 0;
    final paymentType = widget.parsedData['paymentType'] ?? 'credit';
    final items = widget.parsedData['items'] as List<dynamic>? ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('confirm_entry', lang)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${AppTranslations.translate('customer', lang)}: $customerName', style: Theme.of(context).textTheme.titleLarge),
                    const Divider(),
                    Text('${AppTranslations.translate('items', lang)}:', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${item["productName"]} x${item["quantity"]}'),
                            Text('₹${item["totalPrice"]}'),
                          ],
                        ),
                      );
                    }),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${AppTranslations.translate('total', lang)}:', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        Text('₹$totalAmount', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${AppTranslations.translate('payment_type', lang)}:'),
                        Chip(
                          label: Text(AppTranslations.translate(paymentType, lang).toUpperCase()),
                          backgroundColor: paymentType == 'credit' ? Colors.red.shade100 : Colors.green.shade100,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                    child: Text(AppTranslations.translate('edit', lang)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveEntry,
                    child: _isSaving
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white))
                        : Text(AppTranslations.translate('save_entry', lang)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
