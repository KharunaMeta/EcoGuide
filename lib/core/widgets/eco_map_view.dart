import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:url_launcher/url_launcher.dart';

import '../../features/campaigns/data/campaign_models.dart';
import '../../features/recycling_centres/data/centre_models.dart';
import '../config/app_config.dart';
import '../theme/eco_assets.dart';
import '../theme/eco_colors.dart';
import '../theme/eco_tokens.dart';
import 'eco_art.dart';

/// Real street map (OpenStreetMap tiles, no API key) with recycling centres,
/// campaigns and the reference point ("you are here").
///
/// Without internet the streets do not load, but the pins still show in the
/// right positions on a plain background.
class EcoMapView extends StatefulWidget {
  const EcoMapView({
    super.key,
    required this.refLat,
    required this.refLng,
    this.centres = const [],
    this.campaigns = const [],
    this.selectedId,
    this.selectedCampaignId,
    this.onSelect,
    this.onSelectCampaign,
    this.showUser = true,
    this.interactive = true,
    this.borderRadius = 0,
    this.bottomInset = 0,
  });

  final List<RecyclingCentre> centres;
  final List<RecyclingCampaign> campaigns;
  final double refLat;
  final double refLng;
  final String? selectedId;
  final String? selectedCampaignId;
  final ValueChanged<String>? onSelect;
  final ValueChanged<String>? onSelectCampaign;
  final bool showUser;

  /// false for small previews inside a scrolling page.
  final bool interactive;
  final double borderRadius;

  /// Height covered by a bottom sheet, so pins are not placed underneath it.
  final double bottomInset;

  /// Replaced in widget tests, which have no network.
  @visibleForTesting
  static TileProvider Function()? debugTileProvider;

  @override
  State<EcoMapView> createState() => _EcoMapViewState();
}

class _EcoMapViewState extends State<EcoMapView> {
  final _controller = MapController();
  bool _ready = false;

  LatLng get _ref => LatLng(widget.refLat, widget.refLng);

  List<LatLng> _points(EcoMapView w) => [
        if (w.showUser) LatLng(w.refLat, w.refLng),
        for (final c in w.centres) LatLng(c.latitude, c.longitude),
        for (final c in w.campaigns) LatLng(c.latitude, c.longitude),
      ];

  LatLng? _selectedPoint(EcoMapView w) {
    for (final c in w.centres) {
      if (c.id == w.selectedId) return LatLng(c.latitude, c.longitude);
    }
    for (final c in w.campaigns) {
      if (c.id == w.selectedCampaignId) return LatLng(c.latitude, c.longitude);
    }
    return null;
  }

  CameraFit get _fit => CameraFit.coordinates(
        coordinates: _points(widget).isEmpty ? [_ref] : _points(widget),
        // Extra room at the top because pins grow upwards from their point.
        padding: EdgeInsets.fromLTRB(36, 80, 36, 28 + widget.bottomInset),
        maxZoom: 15.5,
      );

  @override
  void didUpdateWidget(EcoMapView old) {
    super.didUpdateWidget(old);
    if (!_ready) return;
    final selected = _selectedPoint(widget);
    if (selected != null && selected != _selectedPoint(old)) {
      final zoom = _controller.camera.zoom;
      _controller.move(selected, zoom < 14.5 ? 14.5 : zoom, offset: Offset(0, -widget.bottomInset / 2));
    } else if (!_samePoints(_points(old), _points(widget))) {
      _controller.fitCamera(_fit);
    }
  }

  static bool _samePoints(List<LatLng> a, List<LatLng> b) => a.length == b.length && a.toSet().containsAll(b);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Marker _pin({
    required LatLng point,
    required bool selected,
    required String label,
    required VoidCallback? onTap,
    required Widget child,
  }) {
    final width = selected ? 64.0 : 54.0;
    return Marker(
      point: point,
      width: width,
      height: width * 150 / 128,
      alignment: Alignment.topCenter, // the pin's tip marks the place
      child: Semantics(
        button: onTap != null,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.fromLTRB(4, 4, 4, 0), child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pins = <(bool, Marker)>[
      for (final c in widget.centres)
        (
          c.id == widget.selectedId,
          _pin(
            point: LatLng(c.latitude, c.longitude),
            selected: c.id == widget.selectedId,
            label: 'Recycling centre: ${c.name}',
            onTap: widget.onSelect == null ? null : () => widget.onSelect!(c.id),
            child: EcoArt(
              c.id == widget.selectedId ? EcoAssets.markerStationSelected : EcoAssets.markerStation,
              fit: BoxFit.contain,
            ),
          ),
        ),
      for (final c in widget.campaigns)
        (
          c.id == widget.selectedCampaignId,
          _pin(
            point: LatLng(c.latitude, c.longitude),
            selected: c.id == widget.selectedCampaignId,
            label: 'Recycling campaign: ${c.title}',
            onTap: widget.onSelectCampaign == null ? null : () => widget.onSelectCampaign!(c.id),
            child: _CampaignPin(selected: c.id == widget.selectedCampaignId),
          ),
        ),
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCameraFit: _fit,
                minZoom: 9,
                maxZoom: 19,
                backgroundColor: const Color(0xFFF1F6DE),
                interactionOptions: InteractionOptions(
                  // No rotation: north stays up, which is easier to read.
                  flags: widget.interactive ? InteractiveFlag.all & ~InteractiveFlag.rotate : InteractiveFlag.none,
                ),
                onMapReady: () => _ready = true,
              ),
              children: [
                TileLayer(
                  urlTemplate: AppConfig.mapTileUrl,
                  userAgentPackageName: AppConfig.androidPackage,
                  tileProvider: EcoMapView.debugTileProvider?.call(),
                ),
                MarkerLayer(markers: [
                  if (widget.showUser)
                    Marker(
                      point: _ref,
                      width: 48,
                      height: 48,
                      child: Semantics(
                        label: 'Reference point on the map',
                        child: const EcoArt(EcoAssets.youSprout, fit: BoxFit.contain),
                      ),
                    ),
                  // The selected pin is drawn last so it is never hidden.
                  for (final p in pins)
                    if (!p.$1) p.$2,
                  for (final p in pins)
                    if (p.$1) p.$2,
                ]),
              ],
            ),
          ),
          // OpenStreetMap's licence requires this credit to stay visible.
          Positioned(
            left: 8,
            top: 8,
            child: Material(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => launchUrl(
                  Uri.parse('https://www.openstreetmap.org/copyright'),
                  mode: LaunchMode.externalApplication,
                ).catchError((_) => false),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: Text('© OpenStreetMap contributors', style: EcoText.caption.copyWith(fontSize: 11)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Orange teardrop with a megaphone, clearly different from the centre pins.
class _CampaignPin extends StatelessWidget {
  const _CampaignPin({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _CampaignPinPainter(selected),
        child: const Align(
          alignment: Alignment(0, -0.42),
          child: FractionallySizedBox(
            widthFactor: 0.5,
            heightFactor: 0.45,
            child: FittedBox(child: Icon(Icons.campaign_rounded, color: EcoColors.deepForest)),
          ),
        ),
      );
}

class _CampaignPinPainter extends CustomPainter {
  const _CampaignPinPainter(this.selected);
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width * 0.42;
    final centre = Offset(size.width / 2, r + 3);
    final shape = Path.combine(
      PathOperation.union,
      Path()..addOval(Rect.fromCircle(center: centre, radius: r)),
      Path()
        ..moveTo(centre.dx - r * 0.8, centre.dy + r * 0.6)
        ..lineTo(size.width / 2, size.height)
        ..lineTo(centre.dx + r * 0.8, centre.dy + r * 0.6)
        ..close(),
    );
    canvas.drawShadow(shape, Colors.black, 3, false);
    canvas.drawPath(shape, Paint()..color = selected ? EcoColors.sunshine : EcoColors.peachOrange);
    canvas.drawPath(
      shape,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_CampaignPinPainter old) => old.selected != selected;
}
