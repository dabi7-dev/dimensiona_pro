import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_data_provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

class MaterialsScreen extends StatefulWidget {
  const MaterialsScreen({super.key});
  @override
  State<MaterialsScreen> createState() => _MaterialsScreenState();
}

class _MaterialsScreenState extends State<MaterialsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _categoryKeys = const ['Todos', 'mampostería', 'piso', 'otros'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _categoryKeys.length, vsync: this);
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  String _catLabel(String c, AppLocalizations l) {
    switch (c) {
      case 'Todos':       return l.materials;
      case 'mampostería': return l.masonry;
      case 'piso':        return l.floor;
      default:            return c;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.materials),
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: _categoryKeys.map((c) => Tab(text: _catLabel(c, l))).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: _categoryKeys.map((cat) => _MaterialList(category: cat)).toList(),
      ),
    );
  }
}

class _MaterialList extends StatelessWidget {
  final String category;
  const _MaterialList({required this.category});

  @override
  Widget build(BuildContext context) {
    final data  = context.watch<AppDataProvider>();
    final items = category == 'Todos' ? data.catalog : data.byCategory(category);

    if (items.isEmpty) {
      return const Center(child: Text('No hay materiales en esta categoría.', style: TextStyle(color: Colors.grey)));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (ctx, i) => _MaterialTile(material: items[i]),
    );
  }
}

class _MaterialTile extends StatelessWidget {
  final MaterialModel material;
  const _MaterialTile({required this.material});

  Color _catColor(String cat) {
    const m = {'mampostería': Color(0xFF607D8B), 'piso': Color(0xFF009688)};
    return m[cat] ?? Colors.grey;
  }

  IconData _catIcon(String cat) {
    const m = {'mampostería': Icons.layers, 'piso': Icons.grid_on};
    return m[cat] ?? Icons.category;
  }

  @override
  Widget build(BuildContext context) {
    final l     = AppLocalizations.of(context)!;
    final color = _catColor(material.category);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(_catIcon(material.category), color: color, size: 22),
        ),
        title: Text(material.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${l.unit}: ${material.unit}  •  ${l.category}: ${material.category}'),
        trailing: Text('\$${material.price.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor, fontSize: 15)),
      ),
    );
  }
}
