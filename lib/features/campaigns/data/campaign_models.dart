import 'package:equatable/equatable.dart';

enum CampaignPhase {
  ongoing('Happening now'),
  upcoming('Coming soon'),
  ended('Ended');

  const CampaignPhase(this.label);
  final String label;
}

/// A recycling event with a place and a start/end time, e.g. a weekend e-waste drive.
class RecyclingCampaign extends Equatable {
  const RecyclingCampaign({
    required this.id,
    required this.title,
    required this.description,
    required this.organiser,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.startsAt,
    required this.endsAt,
    required this.acceptedCategoryIds,
    this.contactNumber,
    this.isDemo = false,
  });

  final String id;
  final String title;
  final String description;
  final String organiser;
  final String locationName;
  final double latitude;
  final double longitude;

  /// Local time.
  final DateTime startsAt;
  final DateTime endsAt;
  final List<String> acceptedCategoryIds;
  final String? contactNumber;

  /// true for sample data that is not a real event (shown with a label in the UI).
  final bool isDemo;

  CampaignPhase phaseAt(DateTime now) {
    if (!now.isBefore(endsAt)) return CampaignPhase.ended;
    return now.isBefore(startsAt) ? CampaignPhase.upcoming : CampaignPhase.ongoing;
  }

  factory RecyclingCampaign.fromJson(Map<String, dynamic> json) => RecyclingCampaign(
        id: json['id'].toString(),
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        organiser: json['organiser'] as String? ?? '',
        locationName: json['locationName'] as String? ?? '',
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        // The API sends UTC; show the phone's local time.
        startsAt: DateTime.parse(json['startsAt'] as String).toLocal(),
        endsAt: DateTime.parse(json['endsAt'] as String).toLocal(),
        acceptedCategoryIds: (json['acceptedCategoryIds'] as List? ?? const []).map((e) => e.toString()).toList(),
        contactNumber: json['contactNumber'] as String?,
        isDemo: json['isDemo'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'organiser': organiser,
        'locationName': locationName,
        'latitude': latitude,
        'longitude': longitude,
        'startsAt': startsAt.toUtc().toIso8601String(),
        'endsAt': endsAt.toUtc().toIso8601String(),
        'acceptedCategoryIds': acceptedCategoryIds,
        'contactNumber': contactNumber,
        'isDemo': isDemo,
      };

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        organiser,
        locationName,
        latitude,
        longitude,
        startsAt,
        endsAt,
        acceptedCategoryIds,
        contactNumber,
        isDemo,
      ];
}
