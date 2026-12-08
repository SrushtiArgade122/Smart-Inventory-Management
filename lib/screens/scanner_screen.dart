import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../database/database_helper.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import 'add_edit_product_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _isProcessing = false;
  String? _lastScannedCode;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleBarcode(String code) async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _lastScannedCode = code;
    });

    final existing = await DatabaseHelper.instance.getProductByBarcode(code);
    if (!mounted) return;

    if (existing != null) {
      await _showExistingProductSheet(existing);
    } else {
      await _showNotFoundDialog(code);
    }

    if (mounted) {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _showExistingProductSheet(Product product) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.productName,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                '${product.category} • ₹${product.price.toStringAsFixed(2)}',
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 8),
              Text(
                'Current Stock: ${product.quantity}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: product.isLowStock ? AppTheme.dangerRed : AppTheme.accentCyan,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        if (product.id != null && product.quantity > 0) {
                          await DatabaseHelper.instance
                              .updateQuantity(product.id!, product.quantity - 1);
                        }
                        if (context.mounted) Navigator.pop(context);
                      },
                      icon: const Icon(Icons.remove),
                      label: const Text('Stock -1'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        if (product.id != null) {
                          await DatabaseHelper.instance
                              .updateQuantity(product.id!, product.quantity + 1);
                        }
                        if (context.mounted) Navigator.pop(context);
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Stock +1'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showNotFoundDialog(String code) async {
    final shouldAdd = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: const Text('Product Not Found'),
        content: Text('No product found for barcode:\n$code\n\nWould you like to add it?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Add Product'),
          ),
        ],
      ),
    );

    if (shouldAdd == true && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddEditProductScreen(initialBarcode: code),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Barcode Scanner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            tooltip: 'Toggle Flash',
            onPressed: () => _controller.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            tooltip: 'Switch Camera',
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: (capture) {
                    final barcodes = capture.barcodes;
                    if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                      _handleBarcode(barcodes.first.rawValue!);
                    }
                  },
                ),
                Center(
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.accentCyan, width: 2.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: AppTheme.cardColor,
            child: Text(
              _lastScannedCode == null
                  ? 'Point the camera at a product barcode or QR code.'
                  : 'Last scanned: $_lastScannedCode',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
