import 'dart:io';

import '../../../core/config/api_routes.dart';
import '../../../core/mock/mock_data.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/network_info.dart';
import '../../../core/utils/app_exceptions.dart';
import 'scan_models.dart';

abstract class ScannerRepository {
  /// Returns null when the item could not be identified.
  /// Throws [OfflineException] / [AiUnavailableException] when the service is unreachable.
  Future<ScanResult?> identify(String imagePath);

  /// Saves whether the user confirmed or corrected the suggestion.
  Future<void> saveAnswer(ScanResult result);
}

/// DEMONSTRATION ONLY. Returns a deterministic *simulated* suggestion; no image
/// analysis happens. Results are flagged `isSimulated` so the UI labels them.
class MockScannerRepository implements ScannerRepository {
  MockScannerRepository(this._network);
  final NetworkInfo _network;

  @override
  Future<ScanResult?> identify(String imagePath) async {
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    if (!_network.isOnline) throw const OfflineException();

    var seed = 7;
    try {
      seed = File(imagePath).lengthSync();
    } catch (_) {
      seed = imagePath.length;
    }
    // ~1 in 8 photos is "unidentified" so the fallback state can be demonstrated.
    if (seed % 8 == 0) return null;
    final outcome = MockData.demoScanOutcomes[seed % MockData.demoScanOutcomes.length];
    return ScanResult(
      id: 'scan-${DateTime.now().millisecondsSinceEpoch}',
      imagePath: imagePath,
      suggestedItem: outcome[1],
      suggestedCategory: outcome[2],
      matchedWasteItemId: outcome[0],
      createdAt: DateTime.now(),
      isSimulated: true,
    );
  }

  @override
  Future<void> saveAnswer(ScanResult result) async {}
}

/// Real API: POST /scan (multipart "image"). The backend calls Gemini
/// server-side (API key never ships in the app) and returns
/// { id, suggestedItem, suggestedCategory, matchedWasteItemId? } or
/// { identified: false }.
class ApiScannerRepository implements ScannerRepository {
  ApiScannerRepository(this._api);
  final ApiClient _api;

  @override
  Future<ScanResult?> identify(String imagePath) async {
    try {
      final json = await _api.postMultipart(ApiRoutes.scan, fields: const {}, filePath: imagePath)
          as Map<String, dynamic>;
      if (json['identified'] == false) return null;
      return ScanResult.fromJson(json, imagePath: imagePath);
    } on UploadException {
      throw const AiUnavailableException();
    }
  }

  @override
  Future<void> saveAnswer(ScanResult result) async {
    await _api.patch(ApiRoutes.scanAnswer(result.id), data: {
      'confirmationStatus': result.confirmationStatus.apiValue,
      if (result.confirmationStatus == ConfirmationStatus.corrected) 'wasteItemId': result.matchedWasteItemId,
    });
  }
}
