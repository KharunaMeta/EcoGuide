import 'dart:convert';

import 'package:ecoguide/core/mock/mock_data.dart';
import 'package:ecoguide/core/permissions/permission_service.dart';
import 'package:ecoguide/core/storage/prefs_store.dart';
import 'package:ecoguide/core/utils/data_result.dart';
import 'package:ecoguide/core/widgets/eco_map_view.dart';
import 'package:ecoguide/features/campaigns/cubit/campaigns_cubit.dart';
import 'package:ecoguide/features/campaigns/data/campaign_models.dart';
import 'package:ecoguide/features/campaigns/data/campaign_repository.dart';
import 'package:ecoguide/features/campaigns/presentation/campaign_card.dart';
import 'package:ecoguide/features/campaigns/presentation/campaign_details_screen.dart';
import 'package:ecoguide/features/recycling_centres/cubit/centres_cubit.dart';
import 'package:ecoguide/features/recycling_centres/data/centre_models.dart';
import 'package:ecoguide/features/recycling_centres/data/centre_repository.dart';
import 'package:ecoguide/features/recycling_centres/presentation/nearby_screen.dart';
import 'package:ecoguide/features/waste_guide/cubit/waste_guide_cubit.dart';
import 'package:ecoguide/features/waste_guide/data/waste_models.dart';
import 'package:ecoguide/features/waste_guide/data/waste_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<RecyclingCentre> _centres = MockData.centres;

class _Centres implements CentreRepository {
  @override
  Future<DataResult<List<RecyclingCentre>>> getCentres() async => DataResult(_centres);
}

class _Campaigns implements CampaignRepository {
  @override
  Future<DataResult<List<RecyclingCampaign>>> getCampaigns() async => DataResult(MockData.campaigns(DateTime.now()));
}

class _Guide implements WasteGuideRepository {
  @override
  Future<DataResult<List<WasteCategory>>> getCategories() async => const DataResult(MockData.categories);
  @override
  Future<DataResult<List<WasteItem>>> getItems() async => DataResult(MockData.wasteItems);
}

class _BlankTiles extends TileProvider {
  static final _pixel = MemoryImage(
      base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII='));
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) => _pixel;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    EcoMapView.debugTileProvider = _BlankTiles.new;
  });
  tearDown(() => EcoMapView.debugTileProvider = null);

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prefs = await PrefsStore.create();
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => const NearbyScreen()),
      GoRoute(path: '/campaign/:id', builder: (_, s) => CampaignDetailsScreen(campaignId: s.pathParameters['id']!)),
    ]);
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CentresCubit(_Centres(), LocationService())..load()),
        BlocProvider(create: (_) => CampaignsCubit(_Campaigns())..load()),
        BlocProvider(create: (_) => WasteGuideCubit(_Guide(), prefs)..load()),
      ],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Finder pin(String label) => find.bySemanticsLabel(RegExp('^$label'));

  testWidgets('map shows centres and campaigns; tapping a campaign opens its details', (tester) async {
    await pump(tester);
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(pin('Recycling campaign: '), findsNWidgets(3));
    expect(pin('Recycling centre: '), findsNWidgets(MockData.centres.length));

    await tester.tap(pin('Recycling campaign: Demo E-waste Drive'));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<CampaignCard>(find.byType(CampaignCard).first).highlighted, isTrue);

    await tester.tap(find.byType(CampaignCard).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Recycling campaign'), findsOneWidget);
    expect(find.text('Happening now'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Campaigns filter hides centres', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Campaigns'));
    await tester.pump(const Duration(seconds: 1));
    expect(pin('Recycling centre: '), findsNothing);
    expect(pin('Recycling campaign: '), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('category from the guide: glass shows the Tzu Chi places, bulbs explain there is none', (tester) async {
    _centres = MockData.centres.where((c) => !c.isDemo).toList();
    addTearDown(() => _centres = MockData.centres);
    await pump(tester);
    final cubit = tester.element(find.byType(NearbyScreen)).read<CentresCubit>();

    cubit.setCategoryFilter('glass');
    await tester.pump(const Duration(seconds: 1));
    expect(pin('Recycling centre: Tzu Chi'), findsNWidgets(4));

    cubit.setCategoryFilter('general');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('No drop-off place found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
