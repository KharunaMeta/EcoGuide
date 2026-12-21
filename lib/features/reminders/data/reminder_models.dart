import 'package:equatable/equatable.dart';

enum ReminderSource {
  demo('demo', 'Sample schedule'),
  personal('personal', 'Personal reminder'),
  official('official', 'Official schedule');

  const ReminderSource(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static ReminderSource fromApi(String? v) =>
      ReminderSource.values.firstWhere((s) => s.apiValue == v, orElse: () => ReminderSource.demo);
}

class CollectionReminder extends Equatable {
  const CollectionReminder({
    required this.id,
    required this.title,
    required this.scheduledDateTime,
    required this.category,
    required this.isEnabled,
    required this.source,
    this.location,
  });

  final String id;
  final String title;
  final DateTime scheduledDateTime;

  /// Display label of the waste stream, e.g. "Recyclables".
  final String category;
  final String? location;
  final bool isEnabled;
  final ReminderSource source;

  CollectionReminder copyWith({bool? isEnabled}) => CollectionReminder(
        id: id,
        title: title,
        scheduledDateTime: scheduledDateTime,
        category: category,
        location: location,
        isEnabled: isEnabled ?? this.isEnabled,
        source: source,
      );

  factory CollectionReminder.fromJson(Map<String, dynamic> json) => CollectionReminder(
        id: json['id'].toString(),
        title: json['title'] as String? ?? '',
        scheduledDateTime: DateTime.parse(json['scheduledDateTime'] as String),
        category: json['category'] as String? ?? 'General',
        location: json['location'] as String?,
        isEnabled: json['isEnabled'] as bool? ?? true,
        source: ReminderSource.fromApi(json['source'] as String?),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'scheduledDateTime': scheduledDateTime.toIso8601String(),
        'category': category,
        'location': location,
        'isEnabled': isEnabled,
        'source': source.apiValue,
      };

  @override
  List<Object?> get props => [id, title, scheduledDateTime, isEnabled, source];
}
