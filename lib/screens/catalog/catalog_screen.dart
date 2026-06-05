import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_data_provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final data = context.watch<AppDataProvider>();
    final filtered = data.catalog
        .where((m) =>
            m.name.toLowerCase().contains(_search.toLowerCase()) ||
            m.category.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(l.catalog)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showMaterialDialog(context),
        icon: const Icon(Icons.add),
        label: Text(l.addMaterial),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar material...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text('No se encontraron materiales.',
                        style: TextStyle(color: Colors.grey)))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) => _CatalogTile(
                      material: filtered[i],
                      onEdit: () =>
                          _showMaterialDialog(ctx, material: filtered[i]),
                      onDelete: () => _confirmDelete(ctx, filtered[i].id),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext ctx, String id) async {
    final l = AppLocalizations.of(ctx)!;
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text(l.delete),
        content: const Text('¿Eliminar este material del catálogo?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.delete, style: const TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true && ctx.mounted)
      ctx.read<AppDataProvider>().deleteMaterial(id);
  }

  void _showMaterialDialog(BuildContext context, {MaterialModel? material}) {
    final l = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => _MaterialDialog(
        material: material,
        l: l,
        onSave: (m) {
          if (material == null) {
            context.read<AppDataProvider>().addMaterial(m);
          } else {
            context.read<AppDataProvider>().updateMaterial(m.id,
                name: m.name,
                unit: m.unit,
                price: m.price,
                category: m.category);
          }
        },
      ),
    );
  }
}

class _CatalogTile extends StatelessWidget {
  final MaterialModel material;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _CatalogTile(
      {required this.material, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Card(
      child: ListTile(
        title: Text(material.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${material.category}  •  por ${material.unit}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('\$${material.price.toStringAsFixed(2)}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                    fontSize: 15)),
            IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: onEdit),
            IconButton(
                icon: const Icon(Icons.delete_outline,
                    size: 20, color: Colors.red),
                onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}

class _MaterialDialog extends StatefulWidget {
  final MaterialModel? material;
  final AppLocalizations l;
  final void Function(MaterialModel) onSave;
  const _MaterialDialog({this.material, required this.l, required this.onSave});
  @override
  State<_MaterialDialog> createState() => _MaterialDialogState();
}

class _MaterialDialogState extends State<_MaterialDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  String _unit = 'pieza';
  String _category = 'mampostería';

  final _units = ['pieza', 'm²', 'm³', 'bolsa'];
  final _cats = ['mampostería', 'piso'];

  @override
  void initState() {
    super.initState();
    if (widget.material != null) {
      _nameCtrl.text = widget.material!.name;
      _priceCtrl.text = widget.material!.price.toString();
      _unit = widget.material!.unit;
      _category = widget.material!.category;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final isEdit = widget.material != null;
    return AlertDialog(
      title: Text(isEdit ? l.edit : l.addMaterial),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
                controller: _nameCtrl,
                decoration: InputDecoration(labelText: l.materialName),
                validator: (v) => v == null || v.isEmpty ? 'Requerido' : null),
            const SizedBox(height: 12),
            TextFormField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.price),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Requerido';
                  if (double.tryParse(v) == null) return 'Número inválido';
                  return null;
                }),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _unit,
              decoration: InputDecoration(labelText: l.unit),
              items: _units
                  .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                  .toList(),
              onChanged: (v) => setState(() => _unit = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: InputDecoration(labelText: l.category),
              items: _cats
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        ElevatedButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final m = MaterialModel(
              id: widget.material?.id ?? const Uuid().v4(),
              name: _nameCtrl.text.trim(),
              unit: _unit,
              price: double.parse(_priceCtrl.text),
              category: _category,
            );
            widget.onSave(m);
            Navigator.pop(context);
          },
          child: Text(isEdit ? l.save : l.addMaterial),
        ),
      ],
    );
  }
}
