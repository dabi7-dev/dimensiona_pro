import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  String _role    = 'contractor';
  bool _editing   = false;
  bool _loading   = false;

  @override
  void initState() {
    super.initState();
    final user  = context.read<AuthProvider>().user;
    _nameCtrl.text = user?.name ?? '';
    _role          = user?.role ?? 'contractor';
  }

  @override
  void dispose() { _nameCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await context.read<AuthProvider>().updateProfile(_nameCtrl.text.trim(), _role);
    if (mounted) {
      setState(() { _loading = false; _editing = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado'), backgroundColor: AppTheme.successColor),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l    = AppLocalizations.of(context)!;
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    final roles = [
      {'value': 'contractor', 'label': l.contractor},
      {'value': 'engineer',   'label': l.engineer},
      {'value': 'architect',  'label': l.architect},
      {'value': 'other',      'label': l.other},
    ];

    String roleLabel(String r) {
      final m = roles.firstWhere((x) => x['value'] == r, orElse: () => {'label': r});
      return m['label'] ?? r;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.profile),
        actions: [
          if (!_editing)
            IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => setState(() => _editing = true))
          else
            TextButton(
              onPressed: () => setState(() => _editing = false),
              child: Text(l.cancel, style: const TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: AppTheme.primaryColor.withOpacity(0.15),
              child: Text(
                (user?.name.isNotEmpty == true) ? user!.name[0].toUpperCase() : 'U',
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
              ),
            ),
            const SizedBox(height: 12),

            if (!_editing) ...[
              Text(user?.name ?? 'Usuario',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(user?.email ?? '', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 8),
              Chip(
                label: Text(roleLabel(user?.role ?? '')),
                backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                labelStyle: const TextStyle(color: AppTheme.primaryColor),
              ),
              const SizedBox(height: 32),
              _InfoCard(items: [
                _InfoItem(icon: Icons.person_outline, label: l.name,  value: user?.name ?? ''),
                _InfoItem(icon: Icons.email_outlined, label: l.email, value: user?.email ?? ''),
                _InfoItem(icon: Icons.work_outline,   label: l.role,  value: roleLabel(user?.role ?? '')),
              ]),
            ] else ...[
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(labelText: l.name, prefixIcon: const Icon(Icons.person_outline)),
                    validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _role,
                    decoration: InputDecoration(labelText: l.role, prefixIcon: const Icon(Icons.work_outline)),
                    items: roles.map((r) => DropdownMenuItem(value: r['value'], child: Text(r['label']!))).toList(),
                    onChanged: (v) => setState(() => _role = v!),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _save,
                      child: _loading
                          ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                          : Text(l.updateProfile),
                    ),
                  ),
                ]),
              ),
            ],

            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.logout, color: Colors.red),
                label: Text(l.logout, style: const TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  context.read<AuthProvider>().signOut();
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<_InfoItem> items;
  const _InfoCard({required this.items});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(children: [
                  Icon(item.icon, color: AppTheme.primaryColor, size: 20),
                  const SizedBox(width: 12),
                  Text('${item.label}:', style: const TextStyle(color: Colors.grey)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item.value, style: const TextStyle(fontWeight: FontWeight.w500))),
                ]),
              )).toList(),
        ),
      ),
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;
  const _InfoItem({required this.icon, required this.label, required this.value});
}
