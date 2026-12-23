class Rokad {
  final int? id;
  final int seasonRecordId;
  final DateTime date;
  final double amount;
  final String? note;

  Rokad({
    this.id,
    required this.seasonRecordId,
    required this.date,
    required this.amount,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'seasonRecordId': seasonRecordId,
      'date': date.toIso8601String(),
      'amount': amount,
      'note': note,
    };
  }

  factory Rokad.fromMap(Map<String, dynamic> map) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return Rokad(
      id: map['id'] != null ? int.parse(map['id'].toString()) : null,
      seasonRecordId: int.parse(map['seasonRecordId'].toString()),
      date: DateTime.parse(map['date'] as String),
      amount: parseDouble(map['amount']),
      note: map['note'] as String?,
    );
  }
}
