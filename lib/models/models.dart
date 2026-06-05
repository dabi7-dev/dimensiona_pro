// ─────────────────────────────────────────
// models/user_model.dart
// ─────────────────────────────────────────
class UserModel {
  final String id;
  String name;
  String email;
  String role; // contractor | engineer | architect | other

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'contractor',
  });
}

// ─────────────────────────────────────────
// models/material_model.dart
// ─────────────────────────────────────────
class MaterialModel {
  final String id;
  String name;
  String unit;    // m², m³, kg, bolsa, pieza, litro
  double price;
  String category; // concreto | mampostería | pintura | piso | acero | otros

  MaterialModel({
    required this.id,
    required this.name,
    required this.unit,
    required this.price,
    required this.category,
  });
}

// ─────────────────────────────────────────
// models/calculation_item.dart
// ─────────────────────────────────────────
class CalculationItem {
  final String materialId;
  final String materialName;
  final String unit;
  final double quantity;
  final double unitPrice;

  CalculationItem({
    required this.materialId,
    required this.materialName,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
  });

  double get total => quantity * unitPrice;
}

// ─────────────────────────────────────────
// models/budget_model.dart
// ─────────────────────────────────────────
class BudgetModel {
  final String id;
  String projectName;
  String calculationType;
  List<CalculationItem> items;
  double totalCost;
  String? notes;
  final DateTime createdAt;

  BudgetModel({
    required this.id,
    required this.projectName,
    required this.calculationType,
    required this.items,
    required this.totalCost,
    this.notes,
    required this.createdAt,
  });
}
