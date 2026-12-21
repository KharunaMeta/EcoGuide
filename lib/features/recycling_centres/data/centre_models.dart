import 'package:equatable/equatable.dart';

class RecyclingCentre extends Equatable {
  const RecyclingCentre({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.acceptedCategoryIds,
    required this.operatingHours,
    required this.description,
    required this.updatedAt,
    this.contactNumber,
    this.isDemo = false,
  });

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final List<String> acceptedCategoryIds;
  final String operatingHours;
  final String? contactNumber;
  final String description;
  final DateTime updatedAt;

  /// true for placeholder data that has not been verified (shown with a label in the UI).
  final bool isDemo;

  bool accepts(String categoryId) => acceptedCategoryIds.contains(categoryId);

  factory RecyclingCentre.fromJson(Map<String, dynamic> json) => RecyclingCentre(
        id: json['id'].toString(),
        name: json['name'] as String? ?? '',
        address: json['address'] as String? ?? '',
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        acceptedCategoryIds:
            (json['acceptedCategoryIds'] as List? ?? const []).map((e) => e.toString()).toList(),
        operatingHours: json['operatingHours'] as String? ?? 'Hours not available',
        contactNumber: json['contactNumber'] as String?,
        description: json['description'] as String? ?? '',
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
        isDemo: json['isDemo'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'acceptedCategoryIds': acceptedCategoryIds,
        'operatingHours': operatingHours,
        'contactNumber': contactNumber,
        'description': description,
        'updatedAt': updatedAt.toIso8601String(),
        'isDemo': isDemo,
      };

  @override
  List<Object?> get props => [id, name, latitude, longitude, acceptedCategoryIds, updatedAt];
}

/// A centre plus its distance from the reference point (if known).
class CentreEntry extends Equatable {
  const CentreEntry(this.centre, this.distanceKm);
  final RecyclingCentre centre;
  final double? distanceKm;

  @override
  List<Object?> get props => [centre, distanceKm];
}
