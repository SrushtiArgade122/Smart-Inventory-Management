import 'package:cloud_firestore/cloud_firestore.dart';
import '../database/database_helper.dart';
import '../models/product.dart';
import '../models/supplier.dart';

class FirebaseSyncService {
  FirebaseSyncService._();
  static final FirebaseSyncService instance = FirebaseSyncService._();

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  Future<void> syncAllToCloud() async {
    final db = DatabaseHelper.instance;
    final products = await db.getAllProducts();
    final sales = await db.getAllSales();
    final suppliers = await db.getAllSuppliers();

    final batch = _firestore.batch();

    for (final product in products) {
      final docRef = _firestore.collection('products').doc('${product.id}');
      batch.set(docRef, product.toMap());
    }

    for (final sale in sales) {
      final docRef = _firestore.collection('sales').doc('${sale.id}');
      batch.set(docRef, sale.toMap());
    }

    for (final supplier in suppliers) {
      final docRef = _firestore.collection('suppliers').doc('${supplier.id}');
      batch.set(docRef, supplier.toMap());
    }

    await batch.commit();
  }

  Future<void> restoreFromCloud() async {
    final db = DatabaseHelper.instance;
    final productsSnap = await _firestore.collection('products').get();
    final suppliersSnap = await _firestore.collection('suppliers').get();

    await db.clearAllProducts();
    for (final doc in productsSnap.docs) {
      final data = Map<String, dynamic>.from(doc.data());
      data['id'] = null;
      await db.insertProduct(Product.fromMap(data));
    }

    for (final doc in suppliersSnap.docs) {
      final data = Map<String, dynamic>.from(doc.data());
      data['id'] = null;
      await db.insertSupplier(Supplier.fromMap(data));
    }
  }
}
