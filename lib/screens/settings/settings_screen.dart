import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l        = AppLocalizations.of(context)!;
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Apariencia ───────────────────────────────────────────
          _SectionTitle(title: l.theme),
          _SettingsCard(children: [
            _SettingsTile(
              icon: Icons.palette_outlined,
              title: l.theme,
              subtitle: _themeLabel(settings.themeMode, l),
              trailing: DropdownButton<ThemeMode>(
                value: settings.themeMode,
                underline: const SizedBox(),
                onChanged: (v) => context.read<SettingsProvider>().setTheme(v!),
                items: [
                  DropdownMenuItem(value: ThemeMode.light,  child: Text(l.themeLight)),
                  DropdownMenuItem(value: ThemeMode.dark,   child: Text(l.themeDark)),
                  DropdownMenuItem(value: ThemeMode.system, child: Text(l.themeSystem)),
                ],
              ),
            ),
          ]),

          const SizedBox(height: 16),

          // ── Idioma ───────────────────────────────────────────────
          _SectionTitle(title: l.language),
          _SettingsCard(children: [
            _SettingsTile(
              icon: Icons.language_outlined,
              title: l.language,
              subtitle: settings.locale.languageCode == 'es' ? 'Español' : 'English',
              trailing: DropdownButton<String>(
                value: settings.locale.languageCode,
                underline: const SizedBox(),
                onChanged: (v) => context.read<SettingsProvider>().setLocale(v!),
                items: const [
                  DropdownMenuItem(value: 'es', child: Text('🇲🇽 Español')),
                  DropdownMenuItem(value: 'en', child: Text('🇺🇸 English')),
                ],
              ),
            ),
          ]),

          const SizedBox(height: 16),

          // ── Moneda (solo MXN) ─────────────────────────────────────
          _SectionTitle(title: l.currency),
          _SettingsCard(children: [
            _SettingsTile(
              icon: Icons.attach_money_outlined,
              title: l.currency,
              subtitle: 'MXN - Peso mexicano',
            ),
          ]),

          const SizedBox(height: 16),

          // ── Acerca de ────────────────────────────────────────────
          _SectionTitle(title: 'Acerca de'),
          _SettingsCard(children: [
            const _SettingsTile(icon: Icons.info_outline,   title: 'Versión',        subtitle: '1.0.0'),
            const _SettingsTile(icon: Icons.construction,   title: 'DimensionaPro',  subtitle: 'Calculadora de materiales para construcción'),
          ]),
        ],
      ),
    );
  }

  String _themeLabel(ThemeMode mode, AppLocalizations l) {
    switch (mode) {
      case ThemeMode.dark:   return l.themeDark;
      case ThemeMode.system: return l.themeSystem;
      default:               return l.themeLight;
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppTheme.primaryColor, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: children.asMap().entries.map((e) => Column(children: [
              e.value,
              if (e.key < children.length - 1) const Divider(height: 1, indent: 54),
            ])).toList(),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  const _SettingsTile({required this.icon, required this.title, required this.subtitle, this.trailing});
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: trailing,
    );
  }
}
