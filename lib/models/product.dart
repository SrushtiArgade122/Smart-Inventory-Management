class Product {
  final int? id;
  final String productName;
  final String category;
  final double price;
  final int quantity;
  final int minimumStock;
  final String barcode;

  const Product({
    this.id,
    required this.productName,
    required this.category,
    required this.price,
    required this.quantity,
    required this.minimumStock,
    required this.barcode,
  });

  bool get isLowStock => quantity <= minimumStock;

  Product copyWith({
    int? id,
    String? productName,
    String? category,
    double? price,
    int? quantity,
    int? minimumStock,
    String? barcode,
  }) {
    return Product(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      category: category ?? this.category,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      minimumStock: minimumStock ?? this.minimumStock,
      barcode: barcode ?? this.barcode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productName': productName,
      'category': category,
      'price': price,
      'quantity': quantity,
      'minimumStock': minimumStock,
      'barcode': barcode,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      productName: map['productName'] as String,
      category: map['category'] as String,
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'] as int,
      minimumStock: map['minimumStock'] as int,
      barcode: (map['barcode'] as String?) ?? '',
    );
  }
}
