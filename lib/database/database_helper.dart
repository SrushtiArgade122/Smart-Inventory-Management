import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../models/supplier.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('smart_inventory.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productName TEXT NOT NULL,
        category TEXT NOT NULL,
        price REAL NOT NULL,
        quantity INTEGER NOT NULL,
        minimumStock INTEGER NOT NULL,
        barcode TEXT NOT NULL
      )
    ''');
    await _createSalesAndSuppliersTables(db);
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createSalesAndSuppliersTables(db);
    }
  }

  Future<void> _createSalesAndSuppliersTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId INTEGER NOT NULL,
        productName TEXT NOT NULL,
        quantitySold INTEGER NOT NULL,
        totalPrice REAL NOT NULL,
        soldAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS suppliers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        category TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertProduct(Product product) async {
    final db = await database;
    return await db.insert('products', product.toMap());
  }

  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final maps = await db.query('products', orderBy: 'id DESC');
    return maps.map((map) => Product.fromMap(map)).toList();
  }

  Future<List<Product>> searchProducts(String query) async {
    final db = await database;
    final maps = await db.query(
      'products',
      where: 'productName LIKE ? OR category LIKE ? OR barcode LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'id DESC',
    );
    return maps.map((map) => Product.fromMap(map)).toList();
  }

  Future<Product?> getProductByBarcode(String barcode) async {
    if (barcode.trim().isEmpty) return null;
    final db = await database;
    final maps = await db.query(
      'products',
      where: 'barcode = ?',
      whereArgs: [barcode.trim()],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Product.fromMap(maps.first);
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> updateQuantity(int id, int newQuantity) async {
    final db = await database;
    final safeQuantity = newQuantity < 0 ? 0 : newQuantity;
    return await db.update(
      'products',
      {'quantity': safeQuantity},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearAllProducts() async {
    final db = await database;
    await db.delete('products');
  }

  Future<void> recordSale(Product product, int quantitySold) async {
    if (product.id == null || quantitySold <= 0 || quantitySold > product.quantity) {
      return;
    }
    final db = await database;
    final sale = Sale(
      productId: product.id!,
      productName: product.productName,
      quantitySold: quantitySold,
      totalPrice: product.price * quantitySold,
      soldAt: DateTime.now().toIso8601String(),
    );
    await db.insert('sales', sale.toMap());
    await updateQuantity(product.id!, product.quantity - quantitySold);
  }

  Future<List<Sale>> getAllSales() async {
    final db = await database;
    final maps = await db.query('sales', orderBy: 'id DESC');
    return maps.map((map) => Sale.fromMap(map)).toList();
  }

  Future<int> insertSupplier(Supplier supplier) async {
    final db = await database;
    return await db.insert('suppliers', supplier.toMap());
  }

  Future<List<Supplier>> getAllSuppliers() async {
    final db = await database;
    final maps = await db.query('suppliers', orderBy: 'id DESC');
    return maps.map((map) => Supplier.fromMap(map)).toList();
  }

  Future<int> updateSupplier(Supplier supplier) async {
    final db = await database;
    return await db.update(
      'suppliers',
      supplier.toMap(),
      where: 'id = ?',
      whereArgs: [supplier.id],
    );
  }

  Future<int> deleteSupplier(int id) async {
    final db = await database;
    return await db.delete(
      'suppliers',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> insertSampleData() async {
    final samples = [
      const Product(
        productName: 'Wireless Mouse',
        category: 'Electronics',
        price: 599.0,
        quantity: 24,
        minimumStock: 5,
        barcode: '8901001001001',
      ),
      const Product(
        productName: 'USB-C Cable 1m',
        category: 'Electronics',
        price: 199.0,
        quantity: 4,
        minimumStock: 10,
        barcode: '8901001001002',
      ),
      const Product(
        productName: 'Notebook A4',
        category: 'Stationery',
        price: 65.0,
        quantity: 45,
        minimumStock: 10,
        barcode: '8901001001003',
      ),
      const Product(
        productName: 'Blue Gel Pen Pack',
        category: 'Stationery',
        price: 120.0,
        quantity: 3,
        minimumStock: 8,
        barcode: '8901001001004',
      ),
      const Product(
        productName: 'Green Tea Box',
        category: 'Groceries',
        price: 250.0,
        quantity: 18,
        minimumStock: 5,
        barcode: '8901001001005',
      ),
    ];

    for (final product in samples) {
      await insertProduct(product);
    }
  }
}
