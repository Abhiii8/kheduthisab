class ApmcPrice {
  final String state;
  final String district;
  final String market;
  final String commodity;
  final String variety;
  final String grade;
  final String arrivalDate;
  final String minPrice;
  final String maxPrice;
  final String modalPrice;
  final String? lastUpdated;

  ApmcPrice({
    required this.state,
    required this.district,
    required this.market,
    required this.commodity,
    required this.variety,
    required this.grade,
    required this.arrivalDate,
    required this.minPrice,
    required this.maxPrice,
    required this.modalPrice,
    this.lastUpdated,
  });

  factory ApmcPrice.fromMap(Map<String, dynamic> map) {
    return ApmcPrice(
      state: map['state']?.toString() ?? '',
      district: map['district']?.toString() ?? '',
      market: map['market']?.toString() ?? '',
      commodity: map['commodity']?.toString() ?? '',
      variety: map['variety']?.toString() ?? '',
      grade: map['grade']?.toString() ?? '',
      arrivalDate: map['arrival_date']?.toString() ?? '',
      minPrice: map['min_price']?.toString() ?? '0',
      maxPrice: map['max_price']?.toString() ?? '0',
      modalPrice: map['modal_price']?.toString() ?? '0',
      lastUpdated: map['last_updated']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'state': state,
      'district': district,
      'market': market,
      'commodity': commodity,
      'variety': variety,
      'grade': grade,
      'arrival_date': arrivalDate,
      'min_price': minPrice,
      'max_price': maxPrice,
      'modal_price': modalPrice,
      'last_updated': lastUpdated,
    };
  }
}
