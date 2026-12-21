import 'package:equatable/equatable.dart';

class WasteCategory extends Equatable {
  const WasteCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.iconKey,
    required this.colourKey,
  });

  final String id;
  final String name;
  final String description;
  final String iconKey;
  final String colourKey;

  static const _short = {
    'paper': 'Paper',
    'plastic': 'Plastic',
    'glass': 'Glass',
    'metal': 'Metal',
    'ewaste': 'E-waste',
    'organic': 'Organic',
    'hazardous': 'Hazardous',
    'textiles': 'Textiles',
    'general': 'General',
  };

  /// Compact label for chips and small cards.
  String get shortName => _short[id] ?? name;

  factory WasteCategory.fromJson(Map<String, dynamic> json) => WasteCategory(
        id: json['id'].toString(),
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        iconKey: json['iconKey'] as String? ?? 'general',
        colourKey: json['colourKey'] as String? ?? 'grey',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'iconKey': iconKey,
        'colourKey': colourKey,
      };

  @override
  List<Object?> get props => [id, name, description, iconKey, colourKey];
}

enum DisposalStatus {
  recyclable('recyclable', 'Recyclable'),
  conditional('conditional', 'Recyclable where accepted'),
  specialHandling('special_handling', 'Special handling required'),
  compostable('compostable', 'Compostable'),
  general('general', 'General waste');

  const DisposalStatus(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static DisposalStatus fromApi(String? v) =>
      DisposalStatus.values.firstWhere((s) => s.apiValue == v, orElse: () => DisposalStatus.general);
}

class WasteItem extends Equatable {
  const WasteItem({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.description,
    required this.disposalStatus,
    required this.disposalInstructions,
    required this.preparationSteps,
    required this.warnings,
    required this.updatedAt,
    this.imageUrl,
    this.source,
  });

  final String id;
  final String name;
  final String categoryId;
  final String description;
  final String? imageUrl;
  final DisposalStatus disposalStatus;
  final List<String> disposalInstructions;
  final List<String> preparationSteps;
  final List<String> warnings;
  final DateTime updatedAt;

  /// Where the guidance comes from (e.g. "EcoGuide admin — verified" or demo note).
  final String? source;

  factory WasteItem.fromJson(Map<String, dynamic> json) => WasteItem(
        id: json['id'].toString(),
        name: json['name'] as String? ?? '',
        categoryId: json['categoryId'].toString(),
        description: json['description'] as String? ?? '',
        imageUrl: json['imageUrl'] as String?,
        disposalStatus: DisposalStatus.fromApi(json['disposalStatus'] as String?),
        disposalInstructions: _strings(json['disposalInstructions']),
        preparationSteps: _strings(json['preparationSteps']),
        warnings: _strings(json['warnings']),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
        source: json['source'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categoryId': categoryId,
        'description': description,
        'imageUrl': imageUrl,
        'disposalStatus': disposalStatus.apiValue,
        'disposalInstructions': disposalInstructions,
        'preparationSteps': preparationSteps,
        'warnings': warnings,
        'updatedAt': updatedAt.toIso8601String(),
        'source': source,
      };

  static List<String> _strings(dynamic v) =>
      v is List ? v.map((e) => e.toString()).toList() : const <String>[];

  @override
  List<Object?> get props => [id, name, categoryId, disposalStatus, updatedAt];
}
