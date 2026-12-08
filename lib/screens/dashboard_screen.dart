import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onNavigateToProducts;

  const DashboardScreen({
    super.key,
    required this.onNavigateToProducts,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Product> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final products = await DatabaseHelper.instance.getAllProducts();
    if (!mounted) return;
    setState(() {
      _products = products;
      _isLoading = false;
    });
  }

  Future<void> _quickRestock(Product product, int delta) async {
    if (product.id == null) return;
    final newQty = product.quantity + delta;
    if (newQty < 0) return;
    await DatabaseHelper.instance.updateQuantity(product.id!, newQty);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final totalProducts = _products.length;
    final totalStock = _products.fold<int>(0, (sum, p) => sum + p.quantity);
    final lowStockProducts = _products.where((p) => p.isLowStock).toList();
    final totalValue = _products.fold<double>(
      0.0,
      (sum, p) => sum + (p.price * p.quantity),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSummaryGrid(
                    totalProducts: totalProducts,
                    totalStock: totalStock,
                    lowStockCount: lowStockProducts.length,
                    totalValue: totalValue,
                  ),
                  const SizedBox(height: 20),
                  _buildStockChartCard(),
                  const SizedBox(height: 20),
                  _buildLowStockSection(lowStockProducts),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryGrid({
    required int totalProducts,
    required int totalStock,
    required int lowStockCount,
    required double totalValue,
  }) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.45,
      children: [
        _StatCard(
          title: 'Total Products',
          value: '$totalProducts',
          icon: Icons.inventory_2_outlined,
          accentColor: AppTheme.accentCyan,
        ),
        _StatCard(
          title: 'Total Stock',
          value: '$totalStock',
          icon: Icons.layers_outlined,
          accentColor: AppTheme.primaryBlue,
        ),
        _StatCard(
          title: 'Low Stock Alerts',
          value: '$lowStockCount',
          icon: Icons.warning_amber_rounded,
          accentColor: lowStockCount > 0 ? AppTheme.dangerRed : AppTheme.successGreen,
        ),
        _StatCard(
          title: 'Inventory Value',
          value: '₹${totalValue.toStringAsFixed(0)}',
          icon: Icons.currency_rupee,
          accentColor: AppTheme.successGreen,
        ),
      ],
    );
  }

  Widget _buildStockChartCard() {
    final topProducts = _products.take(5).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Stock Overview (Top 5 Products)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (topProducts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Add products to view stock chart.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              )
            else
              SizedBox(
                height: 180,
                child: BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: true, reservedSize: 32),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final idx = value.toInt();
                            if (idx < 0 || idx >= topProducts.length) {
                              return const SizedBox.shrink();
                            }
                            final name = topProducts[idx].productName;
                            final label = name.length > 6 ? '${name.substring(0, 6)}..' : name;
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                label,
                                style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: List.generate(topProducts.length, (index) {
                      final product = topProducts[index];
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: product.quantity.toDouble(),
                            color: product.isLowStock ? AppTheme.dangerRed : AppTheme.accentCyan,
                            width: 18,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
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
    );
  }

  Widget _buildLowStockSection(List<Product> lowStockProducts) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Low Stock Alerts',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: widget.onNavigateToProducts,
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (lowStockProducts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: AppTheme.successGreen),
                    SizedBox(width: 8),
                    Text(
                      'All products are well stocked!',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              )
            else
              ...lowStockProducts.map(
                (product) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.dangerRed.withValues(alpha: 0.15),
                    child: const Icon(Icons.warning_amber_rounded, color: AppTheme.dangerRed),
                  ),
                  title: Text(product.productName),
                  subtitle: Text(
                    'Qty: ${product.quantity} (Min: ${product.minimumStock})',
                    style: const TextStyle(color: AppTheme.dangerRed),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: AppTheme.accentCyan),
                    tooltip: 'Restock +1',
                    onPressed: () => _quickRestock(product, 1),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(icon, color: accentColor, size: 20),
              ],
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
