import 'package:equatable/equatable.dart';

enum ConfirmationStatus {
  pending('pending'),
  confirmed('confirmed'),
  corrected('corrected'),
  rejected('rejected');

  const ConfirmationStatus(this.apiValue);
  final String apiValue;

  static ConfirmationStatus fromApi(String? v) =>
      ConfirmationStatus.values.firstWhere((s) => s.apiValue == v, orElse: () => ConfirmationStatus.pending);
}

class ScanResult extends Equatable {
  const ScanResult({
    required this.id,
    required this.imagePath,
    required this.suggestedItem,
    required this.suggestedCategory,
    required this.createdAt,
    this.matchedWasteItemId,
    this.aiDisposalSteps = const [],
    this.aiWarnings = const [],
    this.confirmationStatus = ConfirmationStatus.pending,
    this.isSimulated = false,
  });

  final String id;
  final String imagePath;
  final String suggestedItem;
  final String suggestedCategory;

  /// Id of the verified EcoGuide waste item the suggestion was matched to.
  final String? matchedWasteItemId;

  /// Steps and warnings written by Gemini when the item is not in the waste guide.
  /// Always shown with a disclaimer; empty when [matchedWasteItemId] is set.
  final List<String> aiDisposalSteps;
  final List<String> aiWarnings;
  final DateTime createdAt;
  final ConfirmationStatus confirmationStatus;

  /// true when produced by the mock repository (shown as "Demonstration result").
  final bool isSimulated;

  ScanResult copyWith({
    String? suggestedItem,
    String? suggestedCategory,
    String? matchedWasteItemId,
    ConfirmationStatus? confirmationStatus,
  }) =>
      ScanResult(
        id: id,
        imagePath: imagePath,
        suggestedItem: suggestedItem ?? this.suggestedItem,
        suggestedCategory: suggestedCategory ?? this.suggestedCategory,
        matchedWasteItemId: matchedWasteItemId ?? this.matchedWasteItemId,
        aiDisposalSteps: aiDisposalSteps,
        aiWarnings: aiWarnings,
        createdAt: createdAt,
        confirmationStatus: confirmationStatus ?? this.confirmationStatus,
        isSimulated: isSimulated,
      );

  factory ScanResult.fromJson(Map<String, dynamic> json, {required String imagePath}) => ScanResult(
        id: json['id'].toString(),
        imagePath: imagePath,
        suggestedItem: json['suggestedItem'] as String? ?? '',
        suggestedCategory: json['suggestedCategory'] as String? ?? '',
        matchedWasteItemId: json['matchedWasteItemId']?.toString(),
        aiDisposalSteps: _lines(json['aiDisposalSteps']),
        aiWarnings: _lines(json['aiWarnings']),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        confirmationStatus: ConfirmationStatus.fromApi(json['confirmationStatus'] as String?),
      );

  static List<String> _lines(Object? value) => value is List ? value.whereType<String>().toList() : const [];

  @override
  List<Object?> get props =>
      [id, suggestedItem, matchedWasteItemId, aiDisposalSteps, aiWarnings, confirmationStatus];
}
