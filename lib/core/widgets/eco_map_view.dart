import 'package:flutter/material.dart';

import '../../features/recycling_centres/data/centre_models.dart';
import '../theme/eco_assets.dart';
import '../theme/eco_colors.dart';
import '../theme/eco_tokens.dart';
import 'eco_art.dart';

/// Illustrated DEMO map. It needs no API key and never crashes when Google
/// Maps is not configured. Marker positions are real lat/lng projected into the
/// box, so swapping this widget for `GoogleMap` later is a drop-in change
/// (see docs/BACKEND_INTEGRATION.md → "Google Maps").
///
/// The cartoon streets, parks and river are decoration only — they are NOT
/// real geography. The station pins and the "you are here" Sprout are placed
/// from the coordinates supplied.
class EcoMapView extends StatelessWidget {
  const EcoMapView({
    super.key,
    required this.centres,
    required this.refLat,
    required this.refLng,
    this.selectedId,
    this.onSelect,
    this.showUser = true,
    this.borderRadius = 0,
    this.showLabel = true,
  });

  final List<RecyclingCentre> centres;
  final double refLat;
  final double refLng;
  final String? selectedId;
  final ValueChanged<String>? onSelect;
  final bool showUser;
  final double borderRadius;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight.isFinite ? box.maxHeight : 200.0;

        // Bounds around reference point + all centres, with padding.
        var minLat = refLat, maxLat = refLat, minLng = refLng, maxLng = refLng;
        for (final c in centres) {
          if (c.latitude < minLat) minLat = c.latitude;
          if (c.latitude > maxLat) maxLat = c.latitude;
          if (c.longitude < minLng) minLng = c.longitude;
          if (c.longitude > maxLng) maxLng = c.longitude;
        }
        final latPad = ((maxLat - minLat) * 0.25).clamp(0.004, 1.0);
        final lngPad = ((maxLng - minLng) * 0.25).clamp(0.004, 1.0);
        minLat -= latPad;
        maxLat += latPad;
        minLng -= lngPad;
        maxLng += lngPad;

        Offset project(double lat, double lng) => Offset(
              (lng - minLng) / (maxLng - minLng) * w,
              (1 - (lat - minLat) / (maxLat - minLat)) * h,
            );

        const pinW = 46.0;
        const pinH = pinW * 150 / 128;
        final user = project(refLat, refLng);

        // Selected marker is drawn last so it is never hidden.
        final ordered = [
          ...centres.where((c) => c.id != selectedId),
          ...centres.where((c) => c.id == selectedId),
        ];

        return Stack(
          children: [
            const Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _MapPainter()))),
            if (showUser)
              Positioned(
                left: user.dx - 80,
                top: user.dy - 80,
                child: IgnorePointer(
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: EcoColors.sky.withValues(alpha: 0.18),
                      border: Border.all(color: EcoColors.sky.withValues(alpha: 0.55), width: 2),
                    ),
                  ),
                ),
              ),
            for (final c in ordered)
              () {
                final p = project(c.latitude, c.longitude);
                final selected = c.id == selectedId;
                final size = selected ? pinW * 1.22 : pinW;
                return Positioned(
                  left: p.dx - size / 2 - 4,
                  top: p.dy - size * 150 / 128 - 4,
                  width: size + 8,
                  height: size * 150 / 128 + 8,
                  child: Semantics(
                    button: true,
                    label: 'Recycling centre: ${c.name}',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onSelect == null ? null : () => onSelect!(c.id),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: EcoArt(selected ? EcoAssets.markerStationSelected : EcoAssets.markerStation, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                );
              }(),
            if (showUser)
              Positioned(
                left: user.dx - 24,
                top: user.dy - 24,
                width: 48,
                height: 48,
                child: Semantics(
                  label: 'Reference point on the map',
                  child: EcoArt(EcoAssets.youSprout, fit: BoxFit.contain),
                ),
              ),
            if (showLabel)
              Positioned(
                left: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: EcoColors.border, width: 2),
                  ),
                  child: Text('Illustrated demo map',
                      style: EcoText.caption.copyWith(fontWeight: FontWeight.w800, color: EcoColors.textPrimary)),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFF1F6DE));

    // City blocks (soft cream / peach / sky roofs).
    final blocks = [
      const Color(0xFFFFF1D6),
      const Color(0xFFFFE3CF),
      const Color(0xFFE3F0FA),
      const Color(0xFFFFF7C9),
    ];
    var k = 0;
    for (var gy = 0; gy < 6; gy++) {
      for (var gx = 0; gx < 5; gx++) {
        final r = Rect.fromLTWH(w * (.02 + gx * .2), h * (.02 + gy * .165), w * .15, h * .115);
        canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(12)), Paint()..color = blocks[(k++ + gy) % blocks.length].withValues(alpha: 0.85));
      }
    }

    // Parks with little trees.
    final park = Paint()..color = const Color(0xFFCDEBA2);
    final parks = [
      Rect.fromLTWH(w * .05, h * .08, w * .28, h * .2),
      Rect.fromLTWH(w * .64, h * .64, w * .31, h * .26),
      Rect.fromLTWH(w * .56, h * .06, w * .2, h * .14),
    ];
    for (final p in parks) {
      canvas.drawRRect(RRect.fromRectAndRadius(p, const Radius.circular(30)), park);
      _trees(canvas, p);
    }

    // River with wave dashes.
    final river = Path()
      ..moveTo(-10, h * .72)
      ..cubicTo(w * .25, h * .55, w * .45, h * .93, w * .70, h * .71)
      ..cubicTo(w * .85, h * .58, w * .95, h * .5, w + 10, h * .47);
    canvas.drawPath(
        river,
        Paint()
          ..color = const Color(0xFFF4E3B0)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .09
          ..strokeCap = StrokeCap.round);
    canvas.drawPath(
        river,
        Paint()
          ..color = EcoColors.turquoise
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .07
          ..strokeCap = StrokeCap.round);
    canvas.drawPath(
        river,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round);

    // Roads: white streets, one sunshine avenue, one winding Sprout path.
    final street = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    final minor = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(Path()..moveTo(w * .35, 0)..quadraticBezierTo(w * .30, h * .5, w * .42, h), street);
    canvas.drawPath(Path()..moveTo(w * .78, 0)..lineTo(w * .70, h), minor);
    canvas.drawPath(Path()..moveTo(0, h * .12)..lineTo(w, h * .18), minor);
    canvas.drawPath(Path()..moveTo(0, h * .88)..lineTo(w * .62, h * .82), minor);

    final avenue = Path()..moveTo(0, h * .38)..quadraticBezierTo(w * .5, h * .28, w, h * .42);
    canvas.drawPath(
        avenue,
        Paint()
          ..color = const Color(0xFFE8C36A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..strokeCap = StrokeCap.round);
    canvas.drawPath(
        avenue,
        Paint()
          ..color = EcoColors.sunshine
          ..style = PaintingStyle.stroke
          ..strokeWidth = 13
          ..strokeCap = StrokeCap.round);
  }

  void _trees(Canvas canvas, Rect area) {
    final dark = Paint()..color = const Color(0xFF7DBB4C);
    final light = Paint()..color = const Color(0xFFA3D767);
    const spots = [(.2, .3), (.55, .25), (.8, .45), (.35, .65), (.7, .75), (.12, .75)];
    for (final s in spots) {
      final c = Offset(area.left + area.width * s.$1, area.top + area.height * s.$2);
      canvas.drawCircle(c.translate(0, 3), 9, Paint()..color = const Color(0x22304528));
      canvas.drawCircle(c, 9, dark);
      canvas.drawCircle(c.translate(-2.5, -2.5), 4.5, light);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
