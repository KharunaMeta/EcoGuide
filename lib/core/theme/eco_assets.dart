/// Central registry of every illustration asset (all original artwork,
/// generated into `assets/illustrations/`). No external or stock images.
library;

/// Sprout's poses. The enum name is the file suffix: `sprout_<name>.png`.
enum SproutPose { wave, scan, hold, map, celebrate, think, empty, error, point, head, peek }

class EcoAssets {
  EcoAssets._();

  static const _root = 'assets/illustrations';

  // ---- Mascot -----------------------------------------------------------
  static String sprout(SproutPose pose) => '$_root/mascot/sprout_${pose.name}.png';

  // ---- Waste objects ----------------------------------------------------
  static String item(String name) => '$_root/items/$name.png';

  /// Category icon key (see WasteCategory.iconKey) -> object illustration.
  static const Map<String, String> categoryArt = {
    'paper': 'newspaper',
    'plastic': 'bottle',
    'glass': 'jar',
    'metal': 'can',
    'ewaste': 'phone',
    'organic': 'food',
    'hazardous': 'battery',
    'textiles': 'tshirt',
    'general': 'trashbag',
  };

  /// Specific illustration for the bundled demo items, by id.
  static const Map<String, String> itemArtById = {
    'w1': 'bottle',
    'w2': 'newspaper',
    'w3': 'box',
    'w4': 'can',
    'w5': 'jar',
    'w6': 'battery',
    'w7': 'phone',
    'w8': 'food',
    'w9': 'bag',
    'w10': 'tincan',
    'w11': 'tshirt',
    'w12': 'bulb',
    'w13': 'foam',
    'w14': 'charger',
    'w15': 'oil',
  };

  /// Keyword fallbacks so backend items (with unknown ids) still get art.
  static const Map<String, String> itemArtByKeyword = {
    'bottle': 'bottle',
    'newspaper': 'newspaper',
    'paper': 'newspaper',
    'cardboard': 'box',
    'box': 'box',
    'aluminium': 'can',
    'aluminum': 'can',
    'steel': 'tincan',
    'tin': 'tincan',
    'can': 'can',
    'jar': 'jar',
    'glass': 'jar',
    'battery': 'battery',
    'phone': 'phone',
    'food': 'food',
    'bag': 'bag',
    'shirt': 'tshirt',
    'cloth': 'tshirt',
    'bulb': 'bulb',
    'light': 'bulb',
    'styrofoam': 'foam',
    'foam': 'foam',
    'charger': 'charger',
    'cable': 'charger',
    'oil': 'oil',
  };

  static const String bins = '$_root/items/bins_row.png';
  static const String station = '$_root/items/station.png';
  static const String binBlue = '$_root/items/bin_blue.png';
  static const String binYellow = '$_root/items/bin_yellow.png';
  static const String binGreen = '$_root/items/bin_green.png';

  // ---- Scenes (WebP) ----------------------------------------------------
  static const String worldHome = '$_root/scenes/world_home.webp';
  static const String onboardingWelcome = '$_root/scenes/onboarding_welcome.webp';
  static const String onboardingScan = '$_root/scenes/onboarding_scan.webp';
  static const String onboardingFind = '$_root/scenes/onboarding_find.webp';

  // ---- Icons ------------------------------------------------------------
  static String icon(String name) => '$_root/icons/$name.png';

  // ---- Map --------------------------------------------------------------
  static const String markerStation = '$_root/map/marker_station.png';
  static const String markerStationSelected = '$_root/map/marker_station_selected.png';
  static const String youSprout = '$_root/map/you_sprout.png';
}
