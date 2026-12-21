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
    this.confirmationStatus = ConfirmationStatus.pending,
    this.isSimulated = false,
  });

  final String id;
  final String imagePath;
  final String suggestedItem;
  final String suggestedCategory;

  /// Id of the verified EcoGuide waste item the suggestion was matched to.
  final String? matchedWasteItemId;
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
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        confirmationStatus: ConfirmationStatus.fromApi(json['confirmationStatus'] as String?),
      );

  @override
  List<Object?> get props => [id, suggestedItem, matchedWasteItemId, confirmationStatus];
}
