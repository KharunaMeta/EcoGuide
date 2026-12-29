import 'package:equatable/equatable.dart';

enum NotificationType {
  collectionReminder('collection_reminder'),
  reportUpdate('report_update'),
  announcement('announcement'),
  campaign('campaign');

  const NotificationType(this.apiValue);
  final String apiValue;

  static NotificationType fromApi(String? v) =>
      NotificationType.values.firstWhere((t) => t.apiValue == v, orElse: () => NotificationType.announcement);
}

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.relatedEntityId,
  });

  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;

  /// The report id for report updates, the campaign id for campaigns.
  final String? relatedEntityId;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        message: message,
        type: type,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
        relatedEntityId: relatedEntityId,
      );

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'].toString(),
        title: json['title'] as String? ?? '',
        message: json['message'] as String? ?? '',
        type: NotificationType.fromApi(json['type'] as String?),
        isRead: json['isRead'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        relatedEntityId: json['relatedEntityId']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'type': type.apiValue,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
        'relatedEntityId': relatedEntityId,
      };

  @override
  List<Object?> get props => [id, isRead, createdAt];
}
