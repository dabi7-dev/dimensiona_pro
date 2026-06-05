import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_data_provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

class CalculatorScreen extends StatefulWidget {
  final String? initialType;
  const CalculatorScreen({super.key, this.initialType});
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _type = 'mampostería';
  List<CalculationItem> _results = [];
  double _total = 0;
  bool _calculated = false;

  final _projectCtrl   = TextEditingController();
  final _notesCtrl     = TextEditingController();
  final _areaCtrl      = TextEditingController();
  final _altCtrl       = TextEditingController();
  final _floorAreaCtrl = TextEditingController();
  String _tileSize     = '30x30';

  @override
  void initState() {
    super.initState();
    if (widget.initialType != null) _type = widget.initialType!;
  }

  @override
  void dispose() {
    _projectCtrl.dispose(); _notesCtrl.dispose();
    _areaCtrl.dispose(); _altCtrl.dispose();
    _floorAreaCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    final data = context.read<AppDataProvider>();
    _results = [];
    _total   = 0;
    switch (_type) {
      case 'mampostería': _calcMasonry(data); break;
      case 'piso':        _calcFloor(data);   break;
    }
    for (final r in _results) _total += r.total;
    setState(() => _calculated = true);
  }

  void _calcMasonry(AppDataProvider data) {
    final area = double.tryParse(_areaCtrl.text) ?? 0;
    final alt  = double.tryParse(_altCtrl.text)  ?? 0;
    if (area <= 0 || alt <= 0) return;
    final m2 = area * alt;
    final double piezas = m2 * 65;
    final mat = data.findById('m-006');
    if (mat != null) {
      _results.add(CalculationItem(materialId: mat.id, materialName: mat.name,
          unit: mat.unit, quantity: piezas.ceil().toDouble(), unitPrice: mat.price));
    }
  }

  void _calcFloor(AppDataProvider data) {
    final area = double.tryParse(_floorAreaCtrl.text) ?? 0;
    if (area <= 0) return;
    final areaConDesperdicio = area * 1.1;
    MaterialModel? tile = _tileSize == '30x30' ? data.findById('m-011') : data.findById('m-012');
    final pegamento = data.findById('m-013');
    if (tile != null) {
      _results.add(CalculationItem(materialId: tile.id, materialName: tile.name,
          unit: tile.unit, quantity: double.parse(areaConDesperdicio.toStringAsFixed(2)), unitPrice: tile.price));
    }
    if (pegamento != null) {
      final bolsas = areaConDesperdicio * 0.3;
      _results.add(CalculationItem(materialId: pegamento.id, materialName: pegamento.name,
          unit: pegamento.unit, quantity: bolsas.ceil().toDouble(), unitPrice: pegamento.price));
    }
  }

  Future<void> _saveBudget() async {
    if (_results.isEmpty) return;
    final name = _projectCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa el nombre del proyecto')),
      );
      return;
    }
    context.read<AppDataProvider>().saveBudget(
          projectName: name,
          calculationType: _type,
          items: _results,
          totalCost: _total,
          notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('¡Presupuesto guardado!'), backgroundColor: AppTheme.successColor),
    );
    setState(() { _calculated = false; _results = []; _total = 0; });
    _projectCtrl.clear(); _notesCtrl.clear();
    _areaCtrl.clear(); _altCtrl.clear(); _floorAreaCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.calculator)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.theme == 'Tema' ? 'Tipo de cálculo' : 'Calculation type',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['mampostería', 'piso']
                    .map((t) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(_typeName(t, l)),
                            selected: _type == t,
                            onSelected: (_) => setState(() { _type = t; _calculated = false; }),
                            selectedColor: AppTheme.primaryColor,
                            labelStyle: TextStyle(color: _type == t ? Colors.white : null),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 24),

            TextFormField(
              controller: _projectCtrl,
              decoration: InputDecoration(
                labelText: l.projectName,
                prefixIcon: const Icon(Icons.folder_outlined),
              ),
            ),
            const SizedBox(height: 20),

            _buildForm(l),
            const SizedBox(height: 24),

            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _calculate,
                icon: const Icon(Icons.calculate),
                label: Text(l.calculate),
              ),
            ),

            if (_calculated && _results.isNotEmpty) ...[
              const SizedBox(height: 28),
              _ResultsCard(results: _results, total: _total, notesCtrl: _notesCtrl, onSave: _saveBudget, l: l),
            ] else if (_calculated && _results.isEmpty) ...[
              const SizedBox(height: 20),
              const Center(child: Text('Ingresa valores válidos para calcular.', style: TextStyle(color: Colors.grey))),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildForm(AppLocalizations l) {
    switch (_type) {
      case 'mampostería':
        return Column(children: [
          TextFormField(controller: _areaCtrl, keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.length, prefixIcon: const Icon(Icons.straighten))),
          const SizedBox(height: 16),
          TextFormField(controller: _altCtrl, keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.height, prefixIcon: const Icon(Icons.height))),
        ]);
      case 'piso':
        return Column(children: [
          TextFormField(controller: _floorAreaCtrl, keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.area, prefixIcon: const Icon(Icons.grid_on))),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _tileSize,
            decoration: const InputDecoration(labelText: 'Tamaño del azulejo', prefixIcon: Icon(Icons.crop_square)),
            items: const [
              DropdownMenuItem(value: '30x30', child: Text('30x30 cm')),
              DropdownMenuItem(value: '45x45', child: Text('45x45 cm')),
            ],
            onChanged: (v) => setState(() => _tileSize = v!),
          ),
        ]);
      default:
        return const SizedBox();
    }
  }

  String _typeName(String t, AppLocalizations l) {
    if (t == 'mampostería') return l.masonry;
    if (t == 'piso') return l.floor;
    return t;
  }
}

class _ResultsCard extends StatelessWidget {
  final List<CalculationItem> results;
  final double total;
  final TextEditingController notesCtrl;
  final VoidCallback onSave;
  final AppLocalizations l;

  const _ResultsCard({required this.results, required this.total,
      required this.notesCtrl, required this.onSave, required this.l});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.result,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const Divider(height: 24),

            ...results.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    Expanded(child: Text(item.materialName, style: const TextStyle(fontSize: 13))),
                    Text('${item.quantity.toStringAsFixed(2)} ${item.unit}',
                        style: const TextStyle(fontSize: 13, color: Colors.grey)),
                    const SizedBox(width: 8),
                    Text('\$${item.total.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  ]),
                )),

            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l.totalCost.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('\$${total.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor, fontSize: 18)),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: notesCtrl,
              maxLines: 2,
              decoration: InputDecoration(labelText: l.notes, prefixIcon: const Icon(Icons.notes)),
            ),
            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.save_outlined),
              label: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }
}
