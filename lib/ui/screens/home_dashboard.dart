import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../core/localization.dart';
import '../../core/constants.dart';
import '../../providers/data_providers.dart';
import 'voice_entry_screen.dart';

class HomeDashboard extends ConsumerWidget {
  const HomeDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportSummaryAsync = ref.watch(reportSummaryProvider);
    final customersAsync = ref.watch(customersProvider);
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.notifications), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${AppConstants.welcomeGreeting} Shopkeeper Ji',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: reportSummaryAsync.when(
                    data: (data) => _buildSummaryCard(
                      context,
                      AppTranslations.translate('credit_given', lang),
                      "₹${data['credit_given'].toStringAsFixed(0)}",
                      Colors.orange.shade100,
                    ),
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, st) => const Text('Error'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: customersAsync.when(
                    data: (customers) {
                      final totalOutstanding = customers.fold<double>(
                        0,
                        (sum, item) => sum + item.totalDue,
                      );
                      return _buildSummaryCard(
                        context,
                        AppTranslations.translate('total_outstanding', lang),
                        "₹${totalOutstanding.toStringAsFixed(0)}",
                        Colors.red.shade100,
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, st) => const Text('Error'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const VoiceEntryScreen()),
                  );
                },
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withValues(alpha: 0.4),
                        blurRadius: 16,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.mic, size: 60, color: Colors.white),
                      const SizedBox(height: 8),
                      Text(
                        AppTranslations.translate('voice_entry', lang),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              '${AppTranslations.translate('pending', lang)} ${AppTranslations.translate('customer', lang)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            customersAsync.when(
              data: (customers) {
                final dueCustomers = customers
                    .where((c) => c.totalDue > 0)
                    .toList();
                if (dueCustomers.isEmpty) {
                  return Text(
                    AppTranslations.translate('no_transactions', lang),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: dueCustomers.length > 3 ? 3 : dueCustomers.length,
                  itemBuilder: (context, index) {
                    final customer = dueCustomers[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.accentColor,
                          child: Text(customer.name[0]),
                        ),
                        title: Text(customer.name),
                        subtitle: Text(customer.phone),
                        trailing: Text(
                          '₹${customer.totalDue.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppTheme.errorColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => const Text('Error loading customers'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String title,
    String amount,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          Text(
            amount,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
