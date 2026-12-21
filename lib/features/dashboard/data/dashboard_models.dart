import 'package:equatable/equatable.dart';

import '../../reminders/data/reminder_models.dart';

/// Home dashboard payload. Counts are plain activity counts — no carbon or
/// environmental-impact claims.
class DashboardData extends Equatable {
  const DashboardData({
    required this.tipTitle,
    required this.tipBody,
    required this.itemsScanned,
    required this.confirmedRecycling,
    required this.reportsSubmitted,
    this.nextReminder,
  });

  final String tipTitle;
  final String tipBody;
  final int itemsScanned;
  final int confirmedRecycling;
  final int reportsSubmitted;
  final CollectionReminder? nextReminder;

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        tipTitle: json['tipTitle'] as String? ?? 'Eco tip',
        tipBody: json['tipBody'] as String? ?? '',
        itemsScanned: (json['itemsScanned'] as num?)?.toInt() ?? 0,
        confirmedRecycling: (json['confirmedRecycling'] as num?)?.toInt() ?? 0,
        reportsSubmitted: (json['reportsSubmitted'] as num?)?.toInt() ?? 0,
        nextReminder: json['nextReminder'] == null
            ? null
            : CollectionReminder.fromJson(json['nextReminder'] as Map<String, dynamic>),
      );

  @override
  List<Object?> get props =>
      [tipTitle, tipBody, itemsScanned, confirmedRecycling, reportsSubmitted, nextReminder];
}
