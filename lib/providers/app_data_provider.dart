import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

const _uuid = Uuid();

class AppDataProvider extends ChangeNotifier {
  // ─── Catálogo de materiales ───────────────────────────────────────────────
  final List<MaterialModel> _catalog = [
    MaterialModel(id: 'm-006', name: 'Tabique rojo',      unit: 'pieza',  price: 4,    category: 'mampostería'),
    MaterialModel(id: 'm-011', name: 'Azulejo 30x30',     unit: 'm²',     price: 120,  category: 'piso'),
    MaterialModel(id: 'm-012', name: 'Piso cerámico 45x45',unit: 'm²',   price: 180,  category: 'piso'),
    MaterialModel(id: 'm-013', name: 'Pegamento para piso',unit: 'bolsa', price: 95,  category: 'piso'),
  ];

  // ─── Historial de presupuestos ────────────────────────────────────────────
  final List<BudgetModel> _budgets = [];

  List<MaterialModel> get catalog => List.unmodifiable(_catalog);
  List<BudgetModel>   get budgets => List.unmodifiable(_budgets);

  // ── Filtrar catálogo por categoría ────────────────────────────────────────
  List<MaterialModel> byCategory(String category) =>
      _catalog.where((m) => m.category == category).toList();

  MaterialModel? findById(String id) {
    try {
      return _catalog.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  // ─── CRUD Catálogo ────────────────────────────────────────────────────────
  void addMaterial(MaterialModel m) {
    _catalog.add(m);
    notifyListeners();
  }

  void updateMaterial(String id,
      {String? name, String? unit, double? price, String? category}) {
    final idx = _catalog.indexWhere((m) => m.id == id);
    if (idx == -1) return;
    final m = _catalog[idx];
    if (name != null)     m.name     = name;
    if (unit != null)     m.unit     = unit;
    if (price != null)    m.price    = price;
    if (category != null) m.category = category;
    notifyListeners();
  }

  void deleteMaterial(String id) {
    _catalog.removeWhere((m) => m.id == id);
    notifyListeners();
  }

  // ─── Presupuestos ─────────────────────────────────────────────────────────
  BudgetModel saveBudget({
    required String projectName,
    required String calculationType,
    required List<CalculationItem> items,
    required double totalCost,
    String? notes,
  }) {
    final budget = BudgetModel(
      id: _uuid.v4(),
      projectName: projectName,
      calculationType: calculationType,
      items: items,
      totalCost: totalCost,
      notes: notes,
      createdAt: DateTime.now(),
    );
    _budgets.insert(0, budget);
    notifyListeners();
    return budget;
  }

  void deleteBudget(String id) {
    _budgets.removeWhere((b) => b.id == id);
    notifyListeners();
  }

  // Totales para el dashboard
  double get grandTotal =>
      _budgets.fold(0, (sum, b) => sum + b.totalCost);
}
