class SeasonRecord {
  final int? id;
  final int year;
  final String season;
  final String labourName;
  final double labourBhag;
  final double totalBhag;
  final String cropType;
  final DateTime createdAt;

  SeasonRecord({
    this.id,
    required this.year,
    required this.season,
    required this.labourName,
    required this.labourBhag,
    required this.totalBhag,
    this.cropType = 'general',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'year': year,
      'season': season,
      'labourName': labourName,
      'labourBhag': labourBhag,
      'totalBhag': totalBhag,
      'cropType': cropType,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SeasonRecord.fromMap(Map<String, dynamic> map) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return SeasonRecord(
      id: map['id'] != null ? int.parse(map['id'].toString()) : null,
      year: int.parse(map['year'].toString()),
      season: map['season'] as String,
      labourName: map['labourName'] ?? '',
      labourBhag: parseDouble(map['labourBhag']),
      totalBhag: parseDouble(map['totalBhag']),
      cropType: map['cropType'] ?? 'general',
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
    );
  }

  SeasonRecord copyWith({
    int? id,
    int? year,
    String? season,
    String? labourName,
    double? labourBhag,
    double? totalBhag,
    String? cropType,
    DateTime? createdAt,
  }) {
    return SeasonRecord(
      id: id ?? this.id,
      year: year ?? this.year,
      season: season ?? this.season,
      labourName: labourName ?? this.labourName,
      labourBhag: labourBhag ?? this.labourBhag,
      totalBhag: totalBhag ?? this.totalBhag,
      cropType: cropType ?? this.cropType,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
