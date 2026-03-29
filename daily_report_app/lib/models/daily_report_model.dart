class MaterialItem {
  final int materialId;
  final int qty;
  final int rapItemId;

  MaterialItem({
    required this.materialId,
    required this.qty,
    required this.rapItemId,
  });

  Map<String, dynamic> toJson() {
    return {"material_id": materialId, "qty": qty, "rap_item_id": rapItemId};
  }
}

class DailyReport {
  final int projectId;
  final String date;
  final String weather;
  final List<MaterialItem> materials;

  DailyReport({
    required this.projectId,
    required this.date,
    required this.weather,
    required this.materials,
  });

  Map<String, dynamic> toJson() {
    return {
      "project_id": projectId,
      "date": date,
      "weather": weather,
      "materials": materials.map((m) => m.toJson()).toList(),
    };
  }
}

class Project {
  final int id;
  final String name;

  Project({required this.id, required this.name});

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(id: json["id"], name: json["name"]);
  }
}

class MaterialModel {
  final int id;
  final String name;
  final String unit;

  MaterialModel({required this.id, required this.name, required this.unit});

  factory MaterialModel.fromJson(Map<String, dynamic> json) {
    return MaterialModel(
      id: json["id"],
      name: json["name"],
      unit: json["unit"] ?? "",
    );
  }
}
