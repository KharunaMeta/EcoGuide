import 'package:equatable/equatable.dart';

enum ActivityType {
  scanned('scanned', 'Scanned'),
  confirmedRecycling('confirmed_recycling', 'Recycling confirmed');

  const ActivityType(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static ActivityType fromApi(String? v) =>
      ActivityType.values.firstWhere((t) => t.apiValue == v, orElse: () => ActivityType.scanned);
}

class RecyclingActivity extends Equatable {
  const RecyclingActivity({
    required this.id,
    required this.userId,
    required this.wasteItemId,
    required this.activityType,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String wasteItemId;
  final ActivityType activityType;
  final DateTime createdAt;

  factory RecyclingActivity.fromJson(Map<String, dynamic> json) => RecyclingActivity(
        id: json['id'].toString(),
        userId: json['userId'].toString(),
        wasteItemId: json['wasteItemId'].toString(),
        activityType: ActivityType.fromApi(json['activityType'] as String?),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'wasteItemId': wasteItemId,
        'activityType': activityType.apiValue,
        'createdAt': createdAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [id, wasteItemId, activityType, createdAt];
}
