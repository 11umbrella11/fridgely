import '../../core/constants/app_constants.dart';

class FoodModel {
  final String foodId;
  final String userId;
  final String name;
  final DateTime expiryDate;
  final String? barcode;
  final String? imageUrl;
  final String zone;
  final String slot;
  final DateTime createdAt;

  const FoodModel({
    required this.foodId,
    required this.userId,
    required this.name,
    required this.expiryDate,
    this.barcode,
    this.imageUrl,
    required this.zone,
    required this.slot,
    required this.createdAt,
  });

  bool get isExpiringSoon {
    final diff = expiryDate.difference(DateTime.now()).inDays;
    return diff >= 0 && diff <= AppConstants.expiryWarningDays;
  }
  bool get isExpired => expiryDate.isBefore(DateTime.now());
  int  get daysLeft  => expiryDate.difference(DateTime.now()).inDays;

  Map<String, dynamic> toMap() => {
    'foodId': foodId, 'userId': userId, 'name': name,
    'expiryDate': expiryDate.toIso8601String(),
    'barcode': barcode, 'imageUrl': imageUrl,
    'zone': zone, 'slot': slot,
    'createdAt': createdAt.toIso8601String(),
  };

  factory FoodModel.fromMap(Map<String, dynamic> m) => FoodModel(
    foodId: m['foodId'], userId: m['userId'], name: m['name'],
    expiryDate: DateTime.parse(m['expiryDate']),
    barcode: m['barcode'], imageUrl: m['imageUrl'],
    zone: m['zone'], slot: m['slot'],
    createdAt: DateTime.parse(m['createdAt']),
  );

  FoodModel copyWith({String? name, DateTime? expiryDate, String? zone, String? slot}) =>
    FoodModel(
      foodId: foodId, userId: userId,
      name: name ?? this.name,
      expiryDate: expiryDate ?? this.expiryDate,
      barcode: barcode, imageUrl: imageUrl,
      zone: zone ?? this.zone,
      slot: slot ?? this.slot,
      createdAt: createdAt,
    );
}
