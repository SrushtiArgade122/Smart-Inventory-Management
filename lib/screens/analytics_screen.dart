import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../theme/app_theme.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  List<Product> _products = [];
  List<Sale> _sales = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() => _isLoading = true);
    final products = await DatabaseHelper.instance.getAllProducts();
    final sales = await DatabaseHelper.instance.getAllSales();
    if (!mounted) return;
    setState(() {
      _products = products;
      _sales = sales;
      _isLoading = false;
    });
  }

  Map<String, int> _getCategoryStock() {
    final Map<String, int> categoryTotals = {};
    for (final product in _products) {
      categoryTotals[product.category] =
          (categoryTotals[product.category] ?? 0) + product.quantity;
    }
    return categoryTotals;
  }

  @override
  Widget build(BuildContext context) {
    final totalProducts = _products.length;
    final availableStock = _products.fold<int>(0, (sum, p) => sum + p.quantity);
    final lowStockCount = _products.where((p) => p.isLowStock).length;
    final totalRevenue = _sales.fold<double>(0.0, (sum, s) => sum + s.totalPrice);
    final totalUnitsSold = _sales.fold<int>(0, (sum, s) => sum + s.quantitySold);
    final categoryStock = _getCategoryStock();
    final categories = categoryStock.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnalytics,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _MetricColumn(label: 'Products', value: '$totalProducts'),
                        _MetricColumn(label: 'Available Stock', value: '$availableStock'),
                        _MetricColumn(
                          label: 'Low Stock',
                          value: '$lowStockCount',
                          valueColor:
                              lowStockCount > 0 ? AppTheme.dangerRed : AppTheme.successGreen,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Category-Wise Stock',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        if (categories.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Text(
                                'No category data available yet.',
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                            ),
                          )
                        else
                          SizedBox(
                            height: 220,
                            child: BarChart(
                              BarChartData(
                                gridData: const FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                titlesData: FlTitlesData(
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  leftTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: true, reservedSize: 32),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        final idx = value.toInt();
                                        if (idx < 0 || idx >= categories.length) {
                                          return const SizedBox.shrink();
                                        }
                                        final name = categories[idx];
                                        final label =
                                            name.length > 7 ? '${name.substring(0, 7)}..' : name;
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 6),
                                          child: Text(
                                            label,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: AppTheme.textSecondary,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                barGroups: List.generate(categories.length, (index) {
                                  final qty = categoryStock[categories[index]] ?? 0;
                                  return BarChartGroupData(
                                    x: index,
                                    barRods: [
                                      BarChartRodData(
                                        toY: qty.toDouble(),
                                        color: AppTheme.primaryBlue,
                                        width: 22,
                                        borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(6),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (categories.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Category Breakdown',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          ...categories.map(
                            (cat) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.folder_outlined,
                                color: AppTheme.accentCyan,
                              ),
                              title: Text(cat),
                              trailing: Text(
                                '${categoryStock[cat]} units',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sales Analytics',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _MetricColumn(
                              label: 'Total Revenue',
                              value: '₹${totalRevenue.toStringAsFixed(0)}',
                              valueColor: AppTheme.successGreen,
                            ),
                            _MetricColumn(
                              label: 'Units Sold',
                              value: '$totalUnitsSold',
                              valueColor: AppTheme.accentCyan,
                            ),
                          ],
                        ),
                        if (_sales.isNotEmpty) ...[
                          const Divider(height: 24),
                          const Text(
                            'Recent Sales',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          ..._sales.take(5).map(
                            (sale) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.receipt_long_outlined,
                                color: AppTheme.successGreen,
                              ),
                              title: Text(sale.productName),
                              subtitle: Text('Qty: ${sale.quantitySold}'),
                              trailing: Text(
                                '₹${sale.totalPrice.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _MetricColumn({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: valueColor ?? AppTheme.accentCyan,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
      ],
    );
  }
}
