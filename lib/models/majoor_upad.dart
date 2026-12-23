import 'dart:convert';

class MajoorUpad {
  final int? id;
  final int seasonRecordId;
  final DateTime date;
  final bool isLumpsum;
  final double labourCount;
  final double perDayAmount;
  final double total;
  final String? note;
  final String wageType;
  final String? subLabourName;

  MajoorUpad({
    this.id,
    required this.seasonRecordId,
    required this.date,
    this.isLumpsum = false,
    this.labourCount = 0.0,
    this.perDayAmount = 0.0,
    this.note,
    this.wageType = 'daily',
    this.subLabourName,
    double? total,
  }) : total = total ?? (isLumpsum ? 0 : (labourCount * perDayAmount));

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'seasonRecordId': seasonRecordId,
      'date': date.toIso8601String(),
      'isLumpsum': isLumpsum ? 1 : 0,
      'labourCount': labourCount,
      'perDayAmount': perDayAmount,
      'total': total,
      'note': note,
      'wageType': wageType,
      'subLabourName': subLabourName,
    };
  }

  factory MajoorUpad.fromMap(Map<String, dynamic> map) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return MajoorUpad(
      id: map['id'] != null ? int.parse(map['id'].toString()) : null,
      seasonRecordId: int.parse(map['seasonRecordId'].toString()),
      date: DateTime.parse(map['date'] as String),
      isLumpsum: (map['isLumpsum'] != null && (map['isLumpsum'].toString() == '1' || map['isLumpsum'].toString() == 'true')),
      labourCount: parseDouble(map['labourCount']),
      perDayAmount: parseDouble(map['perDayAmount']),
      total: parseDouble(map['total']),
      note: map['note'] as String?,
      wageType: map['wageType'] ?? 'daily',
      subLabourName: map['subLabourName'] as String?,
    );
  }

  factory MajoorUpad.fromJson(String source) => MajoorUpad.fromMap(json.decode(source));

  factory MajoorUpad.fromJsonMap(Map<String, dynamic> json) {
    return MajoorUpad(
      id: json['id'] != null ? int.parse(json['id'].toString()) : null,
      seasonRecordId: int.parse(json['seasonRecordId'].toString()),
      date: DateTime.parse(json['date'] as String),
      isLumpsum: json['isLumpsum'] == 1 || json['isLumpsum'] == true,
      labourCount: double.tryParse(json['labourCount'].toString()) ?? 0,
      perDayAmount: double.tryParse(json['perDayAmount'].toString()) ?? 0,
      total: double.tryParse(json['total'].toString()) ?? 0,
      note: json['note'],
      wageType: json['wageType'] ?? 'daily',
      subLabourName: json['subLabourName'],
    );
  }
}
