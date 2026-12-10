class Supplier {
  final int? id;
  final String name;
  final String phone;
  final String email;
  final String category;

  const Supplier({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'category': category,
    };
  }

  factory Supplier.fromMap(Map<String, dynamic> map) {
    return Supplier(
      id: map['id'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: (map['email'] as String?) ?? '',
      category: map['category'] as String,
    );
  }
}
