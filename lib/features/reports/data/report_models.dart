import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum ReportCategory {
  illegalDumping('illegal_dumping', 'Illegal dumping', 'Waste left in places it should not be.',
      Icons.delete_sweep_rounded),
  overflowingBin('overflowing_bin', 'Overflowing waste bin', 'A public bin that is full or spilling.',
      Icons.delete_outline_rounded),
  incorrectCentreInfo('incorrect_centre_info', 'Incorrect centre information',
      'Wrong address, hours or accepted items.', Icons.edit_location_alt_rounded),
  other('other', 'Other waste issue', 'Anything else waste-related.', Icons.more_horiz_rounded);

  const ReportCategory(this.apiValue, this.label, this.description, this.icon);
  final String apiValue;
  final String label;
  final String description;
  final IconData icon;

  static ReportCategory fromApi(String? v) =>
      ReportCategory.values.firstWhere((c) => c.apiValue == v, orElse: () => ReportCategory.other);
}

enum ReportStatus {
  submitted('submitted', 'Submitted'),
  underReview('under_review', 'Under review'),
  approved('approved', 'Approved'),
  rejected('rejected', 'Rejected');

  const ReportStatus(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static ReportStatus fromApi(String? v) =>
      ReportStatus.values.firstWhere((s) => s.apiValue == v, orElse: () => ReportStatus.submitted);
}

class WasteReport extends Equatable {
  const WasteReport({
    required this.id,
    required this.userId,
    required this.category,
    required this.description,
    required this.locationDescription,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.imageUrl,
    this.latitude,
    this.longitude,
    this.adminResponse,
  });

  final String id;
  final String userId;
  final ReportCategory category;
  final String description;

  /// Remote URL (from the API) or a local file path (just submitted, mock mode).
  final String? imageUrl;
  final double? latitude;
  final double? longitude;
  final String locationDescription;
  final ReportStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? adminResponse;

  /// Human-friendly reference number, e.g. "ECO-1042".
  String get reference => id.toUpperCase().startsWith('ECO') ? id : 'ECO-${id.toUpperCase()}';

  WasteReport copyWith({ReportStatus? status, DateTime? updatedAt, String? adminResponse}) => WasteReport(
        id: id,
        userId: userId,
        category: category,
        description: description,
        locationDescription: locationDescription,
        status: status ?? this.status,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        imageUrl: imageUrl,
        latitude: latitude,
        longitude: longitude,
        adminResponse: adminResponse ?? this.adminResponse,
      );

  factory WasteReport.fromJson(Map<String, dynamic> json) => WasteReport(
        id: json['id'].toString(),
        userId: json['userId'].toString(),
        category: ReportCategory.fromApi(json['category'] as String?),
        description: json['description'] as String? ?? '',
        imageUrl: json['imageUrl'] as String?,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        locationDescription: json['locationDescription'] as String? ?? '',
        status: ReportStatus.fromApi(json['status'] as String?),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
        adminResponse: json['adminResponse'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'category': category.apiValue,
        'description': description,
        'imageUrl': imageUrl,
        'latitude': latitude,
        'longitude': longitude,
        'locationDescription': locationDescription,
        'status': status.apiValue,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'adminResponse': adminResponse,
      };

  @override
  List<Object?> get props => [id, status, updatedAt, adminResponse];
}
