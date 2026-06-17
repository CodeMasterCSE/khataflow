import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/data_providers.dart';
import '../../core/theme.dart';
import '../../core/localization.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportSummaryAsync = ref.watch(reportSummaryProvider);
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('reports', lang)),
        elevation: 0,
      ),
      body: reportSummaryAsync.when(
        data: (data) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Today\'s Overview',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        AppTranslations.translate('total_sales', lang),
                        '₹${data["today_sales"]}',
                        Colors.blue.shade100,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        AppTranslations.translate('credit_given', lang),
                        '₹${data["credit_given"]}',
                        Colors.red.shade100,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        AppTranslations.translate('amount_recovered', lang),
                        '₹${data["amount_recovered"]}',
                        Colors.green.shade100,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        AppTranslations.translate('most_sold_item', lang),
                        data['most_sold_item'].toString(),
                        Colors.purple.shade100,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                const Text(
                  'Weekly Credit Chart',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Center(
                    child: Builder(
                      builder: (context) {
                        final weeklyCredit = data['weekly_credit'] as List<double>? ?? List.filled(7, 0.0);
                        final weeklyLabels = data['weekly_labels'] as List<String>? ?? ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                        
                        // Find max credit to scale the bars (max 150 height)
                        final maxCredit = weeklyCredit.reduce((a, b) => a > b ? a : b);
                        final scale = maxCredit > 0 ? 150 / maxCredit : 1.0;

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(7, (i) {
                            // If maxCredit is 0, bar height is 10
                            final val = weeklyCredit[i];
                            final barHeight = maxCredit > 0 ? (val * scale).clamp(10.0, 150.0) : 10.0;
                            return _buildBar(barHeight, weeklyLabels[i], val);
                          }),
                        );
                      }
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Card(
                  color: AppTheme.accentColor.withValues(alpha: 0.3),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'AI Insight',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${data["most_sold_item"]} is your most sold item this week. Consider stocking up!',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(double height, String label, double amount) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (amount > 0)
          Text(
            amount >= 1000 ? '${(amount / 1000).toStringAsFixed(1)}k' : amount.toStringAsFixed(0),
            style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
        const SizedBox(height: 4),
        Container(
          width: 30,
          height: height,
          decoration: const BoxDecoration(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
      ],
    );
  }
}
