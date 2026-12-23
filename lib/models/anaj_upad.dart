class AnajUpad {
  final int? id;
  final int seasonRecordId;
  final String cropName;
  final double productionMann;
  final double pricePerMann;
  final double totalIncome;
  final String unit; // 'mann' or 'kg'
  final bool isLabourWithdrawal;
  final bool isLumpsum;

  AnajUpad({
    this.id,
    required this.seasonRecordId,
    required this.cropName,
    required this.productionMann,
    required this.pricePerMann,
    double? totalIncome,
    this.unit = 'mann',
    this.isLabourWithdrawal = false,
    this.isLumpsum = false,
  }) : totalIncome = totalIncome ?? (isLumpsum ? 0 : (productionMann * pricePerMann));

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'seasonRecordId': seasonRecordId,
      'cropName': cropName,
      'productionMann': productionMann,
      'pricePerMann': pricePerMann,
      'totalIncome': totalIncome,
      'unit': unit,
      'isLabourWithdrawal': isLabourWithdrawal ? 1 : 0,
      'isLumpsum': isLumpsum ? 1 : 0,
    };
  }

  factory AnajUpad.fromMap(Map<String, dynamic> map) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return AnajUpad(
      id: map['id'] != null ? int.parse(map['id'].toString()) : null,
      seasonRecordId: int.parse(map['seasonRecordId'].toString()),
      cropName: map['cropName'] as String,
      productionMann: parseDouble(map['productionMann']),
      pricePerMann: parseDouble(map['pricePerMann']),
      totalIncome: parseDouble(map['totalIncome']),
      unit: map['unit'] as String? ?? 'mann',
      isLabourWithdrawal: (map['isLabourWithdrawal'] != null && (map['isLabourWithdrawal'].toString() == '1' || map['isLabourWithdrawal'].toString() == 'true')),
      isLumpsum: (map['isLumpsum'] != null && (map['isLumpsum'].toString() == '1' || map['isLumpsum'].toString() == 'true')),
    );
  }
}
