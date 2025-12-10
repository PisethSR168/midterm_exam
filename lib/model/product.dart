class Product {
  final int productId;
  final String productName;
  final String category;
  final String description;
  final int qty;
  final double unitPrice;
  final String? productImage;
  final String status;

  Product({
    required this.productId,
    required this.productName,
    required this.category,
    required this.description,
    required this.qty,
    required this.unitPrice,
    this.productImage,
    required this.status,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      productId: int.tryParse(json['product_id'].toString()) ?? 0,
      productName: json['product_name'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      qty: int.tryParse(json['qty'].toString()) ?? 0,
      unitPrice: double.tryParse(json['unit_price'].toString()) ?? 0.0,
      productImage: (json['product_image'] == null ||
              json['product_image'] == "NULL" ||
              json['product_image'] == "")
          ? null
          : json['product_image'],
      status: json['status'] ?? '',
    );
  }
}
