import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import 'add_edit_product_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Product> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts([String query = '']) async {
    setState(() => _isLoading = true);
    final results = query.trim().isEmpty
        ? await DatabaseHelper.instance.getAllProducts()
        : await DatabaseHelper.instance.searchProducts(query.trim());
    if (!mounted) return;
    setState(() {
      _products = results;
      _isLoading = false;
    });
  }

  Future<void> _changeQuantity(Product product, int delta) async {
    if (product.id == null) return;
    final newQty = product.quantity + delta;
    if (newQty < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Stock quantity cannot be negative'),
          backgroundColor: AppTheme.warningAmber,
        ),
      );
      return;
    }
    await DatabaseHelper.instance.updateQuantity(product.id!, newQty);
    await _loadProducts(_searchController.text);
  }

  Future<void> _sellProduct(Product product) async {
    if (product.quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Out of stock! Restock before selling.'),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
      return;
    }

    final qtyController = TextEditingController(text: '1');
    final sold = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text('Sell ${product.productName}'),
        content: TextField(
          controller: qtyController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Quantity Sold (Max: ${product.quantity})',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final qty = int.tryParse(qtyController.text.trim());
              if (qty != null && qty > 0 && qty <= product.quantity) {
                Navigator.pop(context, qty);
              }
            },
            child: const Text('Record Sale'),
          ),
        ],
      ),
    );
    qtyController.dispose();

    if (sold != null) {
      await DatabaseHelper.instance.recordSale(product, sold);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sold $sold x ${product.productName}'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
      await _loadProducts(_searchController.text);
    }
  }

  Future<void> _deleteProduct(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: const Text('Delete Product'),
        content: Text('Delete "${product.productName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerRed),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && product.id != null) {
      await DatabaseHelper.instance.deleteProduct(product.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product deleted'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
      await _loadProducts(_searchController.text);
    }
  }

  Future<void> _openAddEdit([Product? product]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditProductScreen(product: product),
      ),
    );
    if (changed == true) {
      await _loadProducts(_searchController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.textPrimary,
        onPressed: () => _openAddEdit(),
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: _loadProducts,
              decoration: InputDecoration(
                hintText: 'Search by name, category, or barcode...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadProducts('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _products.isEmpty
                    ? const Center(
                        child: Text(
                          'No products found. Tap + Add Product to start.',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                        itemCount: _products.length,
                        itemBuilder: (context, index) {
                          final product = _products[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          product.productName,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      if (product.isLowStock)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.dangerRed.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Text(
                                            'LOW STOCK',
                                            style: TextStyle(
                                              color: AppTheme.dangerRed,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${product.category} • ₹${product.price.toStringAsFixed(2)}',
                                    style: const TextStyle(color: AppTheme.textSecondary),
                                  ),
                                  if (product.barcode.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Barcode: ${product.barcode}',
                                      style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.remove_circle_outline),
                                            color: AppTheme.warningAmber,
                                            onPressed: () => _changeQuantity(product, -1),
                                          ),
                                          Text(
                                            'Qty: ${product.quantity}',
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.add_circle_outline),
                                            color: AppTheme.accentCyan,
                                            onPressed: () => _changeQuantity(product, 1),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.point_of_sale),
                                            color: AppTheme.successGreen,
                                            tooltip: 'Record Sale',
                                            onPressed: () => _sellProduct(product),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.edit_outlined),
                                            color: AppTheme.primaryBlue,
                                            onPressed: () => _openAddEdit(product),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline),
                                            color: AppTheme.dangerRed,
                                            onPressed: () => _deleteProduct(product),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
