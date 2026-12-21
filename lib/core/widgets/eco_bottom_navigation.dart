import 'package:flutter/material.dart';

import '../theme/eco_assets.dart';
import '../theme/eco_colors.dart';
import '../theme/eco_tokens.dart';
import 'eco_art.dart';

/// Five-item bottom navigation with illustrated icons. The centre "Scan"
/// action is a raised Sunshine button so the signature feature is always one
/// tap away.
class EcoBottomNavigation extends StatelessWidget {
  const EcoBottomNavigation({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = <_NavItem>[
    _NavItem('Home', 'home'),
    _NavItem('Guide', 'guide'),
    _NavItem('Scan', 'scan'),
    _NavItem('Nearby', 'nearby'),
    _NavItem('Profile', 'profile'),
  ];

  @override
  Widget build(BuildContext context) {
    // Keep labels inside the bar even with large system fonts.
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(textScaler: media.textScaler.clamp(maxScaleFactor: 1.15)),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          border: Border(top: BorderSide(color: EcoColors.border, width: 2)),
          boxShadow: [BoxShadow(color: Color(0x26304528), blurRadius: 18, offset: Offset(0, -4))],
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SizedBox(
                height: 76,
                child: Row(
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      Expanded(
                        child: i == 2
                            ? _ScanButton(item: _items[i], selected: currentIndex == i, onTap: () => onTap(i))
                            : _NavButton(item: _items[i], selected: currentIndex == i, onTap: () => onTap(i)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.iconName);
  final String label;
  final String iconName;
}

/// Illustrated icon: full colour when selected, soft and desaturated otherwise.
class _NavIcon extends StatelessWidget {
  const _NavIcon({required this.name, required this.selected, this.size = 34});
  final String name;
  final bool selected;
  final double size;

  static const _grey = ColorFilter.matrix(<double>[
    0.33, 0.33, 0.33, 0, 0, //
    0.33, 0.33, 0.33, 0, 0,
    0.33, 0.33, 0.33, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final art = EcoArt(EcoAssets.icon(name), width: size, height: size);
    if (selected) return art;
    return Opacity(opacity: 0.62, child: ColorFiltered(colorFilter: _grey, child: art));
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? EcoColors.meadow : EcoColors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
              decoration: BoxDecoration(
                color: selected ? EcoColors.pistachio.withValues(alpha: 0.7) : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: AnimatedScale(
                scale: selected ? 1.08 : 1,
                duration: const Duration(milliseconds: 220),
                child: _NavIcon(name: item.iconName, selected: selected),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              style: EcoText.caption.copyWith(
                fontSize: 12,
                color: color,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanButton extends StatelessWidget {
  const _ScanButton({required this.item, required this.selected, required this.onTap});

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Scan an item',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned(
              top: -22,
              child: Container(
                width: 66,
                height: 66,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: EcoColors.sunshine,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [
                    const BoxShadow(color: EcoColors.sunshineDark, offset: Offset(0, 4)),
                    BoxShadow(color: EcoColors.deepForest.withValues(alpha: 0.22), blurRadius: 12, offset: const Offset(0, 8)),
                  ],
                ),
                child: EcoArt(EcoAssets.icon('scan')),
              ),
            ),
            Positioned(
              bottom: 6,
              child: Text(
                item.label,
                style: EcoText.caption.copyWith(fontSize: 12, color: EcoColors.meadow, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
