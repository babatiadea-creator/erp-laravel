/// Model untuk Equipment Usage
///
/// Digunakan untuk mengirim data alat berat (HM) ke API
class EquipmentUsage {
  final String equipmentName;
  final int hmStart;
  final int hmEnd;

  EquipmentUsage({
    required this.equipmentName,
    required this.hmStart,
    required this.hmEnd,
  });

  /// Convert ke JSON untuk request body
  Map<String, dynamic> toJson() {
    return {
      'equipment_name': equipmentName,
      'hm_start': hmStart,
      'hm_end': hmEnd,
    };
  }

  /// Factory constructor dari JSON response
  factory EquipmentUsage.fromJson(Map<String, dynamic> json) {
    return EquipmentUsage(
      equipmentName: json['equipment_name'] ?? '',
      hmStart: json['hm_start'] ?? 0,
      hmEnd: json['hm_end'] ?? 0,
    );
  }

  /// Validasi data sebelum submit
  bool isValid() {
    return equipmentName.isNotEmpty &&
        hmStart >= 0 &&
        hmEnd >= 0 &&
        hmEnd >= hmStart;
  }
}
