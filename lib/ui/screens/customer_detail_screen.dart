import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/customer.dart';
import '../../core/theme.dart';
import '../../core/localization.dart';
import '../../providers/data_providers.dart';
import 'reminder_screen.dart';

class CustomerDetailScreen extends ConsumerWidget {
  final Customer customer;

  const CustomerDetailScreen({super.key, required this.customer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(customerEntriesProvider(customer.id!));
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(customer.name), 
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final nameController = TextEditingController(text: customer.name);
              final phoneController = TextEditingController(text: customer.phone);
              
              await showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Edit Customer'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
                      TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Contact Number'), keyboardType: TextInputType.phone),
                    ],
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    ElevatedButton(
                      onPressed: () async {
                        if (nameController.text.trim().isNotEmpty) {
                          final db = ref.read(databaseProvider);
                          final updatedCustomer = customer.copyWith(
                            name: nameController.text.trim(),
                            phone: phoneController.text.trim()
                          );
                          await db.updateCustomer(updatedCustomer);
                          ref.invalidate(customersProvider);
                          if (ctx.mounted) {
                            Navigator.pop(ctx); // close dialog
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => CustomerDetailScreen(customer: updatedCustomer)),
                            );
                          }
                        }
                      },
                      child: const Text('Save'),
                    ),
                  ],
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Customer'),
                  content: Text('Are you sure you want to delete ${customer.name}? This will also delete all their transactions.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true), 
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
              
              if (confirm == true) {
                final db = ref.read(databaseProvider);
                await db.deleteCustomer(customer.id!);
                ref.invalidate(customersProvider);
                ref.invalidate(customerEntriesProvider);
                ref.invalidate(reportSummaryProvider);
                if (context.mounted) {
                  Navigator.pop(context); // Go back to the Khata list
                }
              }
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppTheme.primaryColor,
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Text(
                  AppTranslations.translate('total_due', lang),
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹${customer.totalDue.toStringAsFixed(0)}',
                  style: Theme.of(
                    context,
                  ).textTheme.displayLarge?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    ElevatedButton.icon(
                      onPressed: customer.totalDue > 0 
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReminderScreen(customer: customer),
                              ),
                            );
                          }
                        : null,
                      icon: const Icon(Icons.message),
                      label: Text(
                        AppTranslations.translate('send_reminder', lang),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentColor,
                        foregroundColor: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              AppTranslations.translate('transaction_timeline', lang),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Expanded(
            child: entriesAsync.when(
              data: (entries) {
                if (entries.isEmpty) {
                  return Center(
                    child: Text(
                      AppTranslations.translate('no_transactions', lang),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final dateStr = DateFormat(
                      'MMM dd, yyyy - hh:mm a',
                    ).format(entry.createdAt);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  dateStr,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  AppTranslations.translate(
                                    entry.paymentType,
                                    lang,
                                  ).toUpperCase(),
                                  style: TextStyle(
                                    color: entry.paymentType == 'credit'
                                        ? AppTheme.errorColor
                                        : Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Fetch items for this entry
                            Consumer(
                              builder: (context, itemRef, child) {
                                final itemsAsync = itemRef.watch(
                                  entryItemsProvider(entry.id!),
                                );
                                return itemsAsync.when(
                                  data: (items) {
                                    return Column(
                                      children: items.map((item) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 4.0,
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '${item.productName} x${item.quantity}',
                                              ),
                                              Text('₹${item.totalPrice}'),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    );
                                  },
                                  loading: () => const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  error: (e, st) =>
                                      const Text('Error loading items'),
                                );
                              },
                            ),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppTranslations.translate('total', lang),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '₹${entry.totalAmount}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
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
          ),
        ],
      ),
    );
  }
}
