class ProductSale {
  final int? id;
  final int seasonRecordId;
  final DateTime saleDate;
  final String productName;
  final double quantity;
  final double pricePerMann;
  final double totalAmount;
  final String? buyerName;
  final String? note;
  final String unit; // 'mann' or 'kg'
  final bool isLumpsum;

  ProductSale({
    this.id,
    required this.seasonRecordId,
    required this.saleDate,
    required this.productName,
    required this.quantity,
    required this.pricePerMann,
    double? totalAmount,
    this.buyerName,
    this.note,
    this.unit = 'mann',
    this.isLumpsum = false,
  }) : totalAmount = totalAmount ?? (isLumpsum ? 0 : (quantity * pricePerMann));

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'seasonRecordId': seasonRecordId,
      'saleDate': saleDate.toIso8601String(),
      'productName': productName,
      'quantity': quantity,
      'pricePerMann': pricePerMann,
      'totalAmount': totalAmount,
      'buyerName': buyerName,
      'note': note,
      'unit': unit,
      'isLumpsum': isLumpsum ? 1 : 0,
    };
  }

  factory ProductSale.fromMap(Map<String, dynamic> map) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return ProductSale(
      id: map['id'] != null ? int.parse(map['id'].toString()) : null,
      seasonRecordId: int.parse(map['seasonRecordId'].toString()),
      saleDate: DateTime.parse(map['saleDate'] as String),
      productName: map['productName'] as String,
      quantity: parseDouble(map['quantity']),
      pricePerMann: parseDouble(map['pricePerMann']),
      totalAmount: parseDouble(map['totalAmount']),
      buyerName: map['buyerName'] as String?,
      note: map['note'] as String?,
      unit: map['unit'] as String? ?? 'mann',
      isLumpsum: (map['isLumpsum'] != null && (map['isLumpsum'].toString() == '1' || map['isLumpsum'].toString() == 'true')),
    );
  }
}
