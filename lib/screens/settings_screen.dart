import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../services/firebase_sync_service.dart';
import '../theme/app_theme.dart';
import 'suppliers_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _syncToCloud(BuildContext context) async {
    try {
      await FirebaseSyncService.instance.syncAllToCloud();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Synced inventory, sales, and suppliers to Firebase!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cloud sync failed (check Firebase setup): $e'),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
    }
  }

  Future<void> _restoreFromCloud(BuildContext context) async {
    try {
      await FirebaseSyncService.instance.restoreFromCloud();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Restored data from Firebase Cloud!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Restore failed (check Firebase setup): $e'),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
    }
  }

  Future<void> _loadSampleData(BuildContext context) async {
    await DatabaseHelper.instance.insertSampleData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sample inventory products added!'),
        backgroundColor: AppTheme.successGreen,
      ),
    );
  }

  Future<void> _clearAllData(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: const Text('Clear All Data'),
        content: const Text('This will delete all products from SQLite. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerRed),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper.instance.clearAllProducts();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All inventory data cleared'),
          backgroundColor: AppTheme.warningAmber,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.local_shipping_outlined, color: AppTheme.accentCyan),
                  title: const Text('Manage Suppliers'),
                  subtitle: const Text('Add, edit, or remove product suppliers'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SuppliersScreen()),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cloud_upload_outlined, color: AppTheme.accentCyan),
                  title: const Text('Sync to Firebase Cloud'),
                  subtitle: const Text('Backup products, sales, and suppliers to Firestore'),
                  onTap: () => _syncToCloud(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cloud_download_outlined, color: AppTheme.primaryBlue),
                  title: const Text('Restore from Firebase Cloud'),
                  subtitle: const Text('Download saved inventory from Firestore'),
                  onTap: () => _restoreFromCloud(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.dataset_outlined, color: AppTheme.accentCyan),
                  title: const Text('Load Sample Products'),
                  subtitle: const Text('Insert 5 demo products for quick testing'),
                  onTap: () => _loadSampleData(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: AppTheme.dangerRed),
                  title: const Text('Clear All Inventory Data'),
                  subtitle: const Text('Remove all records from local SQLite database'),
                  onTap: () => _clearAllData(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About Smart Inventory App',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Version 1.0.0\n'
                    'Built with Flutter, Dart, SQLite (sqflite), Mobile Scanner, and FL Chart.\n'
                    'All data is stored locally on your Android device.',
                    style: TextStyle(color: AppTheme.textSecondary, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
