import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/supplier.dart';
import '../theme/app_theme.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  List<Supplier> _suppliers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  Future<void> _loadSuppliers() async {
    setState(() => _isLoading = true);
    final suppliers = await DatabaseHelper.instance.getAllSuppliers();
    if (!mounted) return;
    setState(() {
      _suppliers = suppliers;
      _isLoading = false;
    });
  }

  Future<void> _showSupplierDialog([Supplier? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final categoryCtrl = TextEditingController(text: existing?.category ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text(existing == null ? 'Add Supplier' : 'Edit Supplier'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Supplier Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email (Optional)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: categoryCtrl,
                decoration: const InputDecoration(labelText: 'Category'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) {
                return;
              }
              final supplier = Supplier(
                id: existing?.id,
                name: nameCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
                email: emailCtrl.text.trim(),
                category: categoryCtrl.text.trim().isEmpty
                    ? 'General'
                    : categoryCtrl.text.trim(),
              );
              if (existing == null) {
                await DatabaseHelper.instance.insertSupplier(supplier);
              } else {
                await DatabaseHelper.instance.updateSupplier(supplier);
              }
              if (context.mounted) Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    categoryCtrl.dispose();

    if (saved == true) {
      await _loadSuppliers();
    }
  }

  Future<void> _deleteSupplier(Supplier supplier) async {
    if (supplier.id == null) return;
    await DatabaseHelper.instance.deleteSupplier(supplier.id!);
    await _loadSuppliers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Suppliers')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.textPrimary,
        onPressed: () => _showSupplierDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Supplier'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _suppliers.isEmpty
              ? const Center(
                  child: Text(
                    'No suppliers added yet.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                  itemCount: _suppliers.length,
                  itemBuilder: (context, index) {
                    final supplier = _suppliers[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.primaryBlue,
                          child: Icon(Icons.local_shipping_outlined, color: Colors.white),
                        ),
                        title: Text(supplier.name),
                        subtitle: Text(
                          '${supplier.category} • ${supplier.phone}',
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: AppTheme.accentCyan),
                              onPressed: () => _showSupplierDialog(supplier),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppTheme.dangerRed),
                              onPressed: () => _deleteSupplier(supplier),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
