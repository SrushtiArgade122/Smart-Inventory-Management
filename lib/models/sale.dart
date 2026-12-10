class Sale {
  final int? id;
  final int productId;
  final String productName;
  final int quantitySold;
  final double totalPrice;
  final String soldAt;

  const Sale({
    this.id,
    required this.productId,
    required this.productName,
    required this.quantitySold,
    required this.totalPrice,
    required this.soldAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'quantitySold': quantitySold,
      'totalPrice': totalPrice,
      'soldAt': soldAt,
    };
  }

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'] as int?,
      productId: map['productId'] as int,
      productName: map['productName'] as String,
      quantitySold: map['quantitySold'] as int,
      totalPrice: (map['totalPrice'] as num).toDouble(),
      soldAt: map['soldAt'] as String,
    );
  }
}
