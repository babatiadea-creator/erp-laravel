/// Model untuk Material Mutation
///
/// Merepresentasikan data mutasi material (stock in/out)
class MaterialMutation {
  final int? id;
  final int materialId;
  final String type; // 'in' atau 'out'
  final double qty;
  final String? description;
  final String? createdAt;
  final String? updatedAt;
  final MaterialModel? material;

  MaterialMutation({
    this.id,
    required this.materialId,
    required this.type,
    required this.qty,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.material,
  });

  /// Factory constructor dari JSON
  factory MaterialMutation.fromJson(Map<String, dynamic> json) {
    return MaterialMutation(
      id: json['id'],
      materialId: json['material_id'],
      type: json['type'],
      qty: double.parse(json['qty'].toString()),
      description: json['description'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      material: json['material'] != null
          ? MaterialModel.fromJson(json['material'])
          : null,
    );
  }

  /// Convert ke JSON untuk request
  Map<String, dynamic> toJson() {
    return {
      'material_id': materialId,
      'type': type,
      'qty': qty,
      if (description != null && description!.isNotEmpty)
        'description': description,
    };
  }

  /// Validasi data
  bool isValid() {
    return materialId > 0 && (type == 'in' || type == 'out') && qty > 0;
  }

  /// Copy dengan perubahan
  MaterialMutation copyWith({
    int? id,
    int? materialId,
    String? type,
    double? qty,
    String? description,
    String? createdAt,
    String? updatedAt,
    MaterialModel? material,
  }) {
    return MaterialMutation(
      id: id ?? this.id,
      materialId: materialId ?? this.materialId,
      type: type ?? this.type,
      qty: qty ?? this.qty,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      material: material ?? this.material,
    );
  }
}

/// Model untuk Material (referensi)
class MaterialModel {
  final int id;
  final String name;
  final String unit;
  final String price;
  final double? stock;

  MaterialModel({
    required this.id,
    required this.name,
    required this.unit,
    required this.price,
    this.stock,
  });

  factory MaterialModel.fromJson(Map<String, dynamic> json) {
    return MaterialModel(
      id: json['id'],
      name: json['name'],
      unit: json['unit'],
      price: json['price'].toString(),
      stock:
          json['stock'] != null ? double.parse(json['stock'].toString()) : null,
    );
  }

  /// Display name untuk dropdown
  String get displayName => '$name ($unit)';
}
