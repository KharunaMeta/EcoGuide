import 'package:ecoguide/core/mock/mock_data.dart';
import 'package:ecoguide/core/network/api_client.dart';
import 'package:ecoguide/core/network/network_info.dart';
import 'package:ecoguide/core/permissions/permission_service.dart';
import 'package:ecoguide/core/storage/prefs_store.dart';
import 'package:ecoguide/core/storage/token_storage.dart';
import 'package:ecoguide/core/utils/app_events.dart';
import 'package:ecoguide/core/utils/app_exceptions.dart';
import 'package:ecoguide/features/history/data/history_repository.dart';
import 'package:ecoguide/features/scanner/cubit/scanner_cubit.dart';
import 'package:ecoguide/features/scanner/data/scan_models.dart';
import 'package:ecoguide/features/scanner/data/scanner_repository.dart';
import 'package:ecoguide/features/scanner/presentation/scan_result_screen.dart';
import 'package:ecoguide/features/waste_guide/cubit/waste_guide_cubit.dart';
import 'package:ecoguide/features/waste_guide/data/waste_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _umbrella = {
  'id': '7',
  'suggestedItem': 'Umbrella',
  'suggestedCategory': 'General waste',
  'matchedWasteItemId': null,
  'aiDisposalSteps': ['Remove the fabric.'],
  'aiWarnings': ['Broken ribs can be sharp.'],
};

/// The real scanner repository on top of a fake backend.
class _FakeApi extends ApiClient {
  _FakeApi({this.saveFails = false}) : super(tokens: InMemoryTokenStorage());
  final bool saveFails;
  final List<(String, Object?)> patches = [];

  @override
  Future<dynamic> postMultipart(
    String path, {
    required Map<String, dynamic> fields,
    String? filePath,
    String fileField = 'image',
  }) async =>
      _umbrella;

  @override
  Future<dynamic> patch(String path, {Object? data}) async {
    patches.add((path, data));
    if (saveFails) throw const ServerException();
    return null;
  }
}

void main() {
  late ScannerCubit scanner;
  late WasteGuideCubit guide;

  Future<_FakeApi> scan({bool saveFails = false}) async {
    final api = _FakeApi(saveFails: saveFails);
    final permissions = PermissionService();
    scanner = ScannerCubit(
      ApiScannerRepository(api),
      ImageService(permissions),
      MockHistoryRepository(DemoSession(), AppEvents()),
      permissions,
    );
    scanner.emit(const ScannerState(status: ScanStatus.previewReady, imagePath: 'photo.jpg'));
    await scanner.identify();
    return api;
  }

  testWidgets('item not in the guide shows AI steps with the disclaimer after confirming', (tester) async {
    final api = (await tester.runAsync(scan))!;
    SharedPreferences.setMockInitialValues({});
    guide = WasteGuideCubit(MockWasteGuideRepository(NetworkInfo()), (await tester.runAsync(PrefsStore.create))!);
    tester.view.physicalSize = const Size(1080, 4000);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MultiBlocProvider(
      providers: [BlocProvider.value(value: scanner), BlocProvider.value(value: guide)],
      child: const MaterialApp(home: ScanResultScreen()),
    ));
    expect(find.text('Remove the fabric.'), findsNothing);

    await tester.tap(find.text('Yes, that is right!'));
    await tester.pump();

    expect(find.text('Remove the fabric.'), findsOneWidget);
    expect(find.text('Broken ribs can be sharp.'), findsOneWidget);
    expect(find.textContaining('They may not be accurate'), findsOneWidget);
    expect(find.textContaining('added to the guide in the future'), findsOneWidget);
    expect(find.text('No verified instructions yet'), findsNothing);
    expect(api.patches.single.$1, '/scan/7');
    expect(api.patches.single.$2, {'confirmationStatus': 'confirmed'});
  });

  test('the answer still shows when saving it fails', () async {
    await scan(saveFails: true);
    scanner.confirm();
    await Future<void>.delayed(Duration.zero);
    expect(scanner.state.result!.confirmationStatus, ConfirmationStatus.confirmed);
    expect(scanner.state.status, ScanStatus.result);
  });
}
