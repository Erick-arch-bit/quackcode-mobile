import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/clients/auth_client.dart';
import '../../../../core/clients/learning_client.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../core/exceptions/api_error_message.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _storage = SecureStorage();
  final _auth = AuthClient();
  final _learning = LearningClient();
  Map<String, dynamic>? _profile;
  Map<String, dynamic>? _stats;
  List<dynamic> _achievements = [];
  bool _loading = true;
  String? _error;

  static final _timezones = <String>[
    'America/Mexico_City',
    'America/Tijuana',
    'America/Cancun',
    'America/Monterrey',
    'America/Bogota',
    'America/Lima',
    'America/Santiago',
    'America/Argentina/Buenos_Aires',
    'America/Los_Angeles',
    'America/Denver',
    'America/Chicago',
    'America/New_York',
    'Europe/Madrid',
    'Europe/London',
    'UTC',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final token = await _storage.readAccessToken();
      if (token == null || token.isEmpty)
        throw Exception('Tu sesión terminó. Inicia sesión de nuevo.');
      final values = await Future.wait<dynamic>([
        _auth.getProfile(accessToken: token),
        _learning.getStats(),
        _learning.getAchievements(),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = values[0] as Map<String, dynamic>;
        _stats = values[1] as Map<String, dynamic>;
        _achievements = values[2] as List<dynamic>;
        _loading = false;
      });
    } catch (error) {
      if (mounted)
        setState(() {
          _loading = false;
          _error = apiErrorMessage(error);
        });
    }
  }

  Future<void> _editProfile() async {
    final profile = _profile;
    if (profile == null) return;
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: profile['display_name'] as String);
    var timezone = profile['timezone'] as String? ?? 'America/Mexico_City';
    if (!_timezones.contains(timezone)) _timezones.add(timezone);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
                title: const Text('Editar perfil'),
                content: Form(
                  key: formKey,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    TextFormField(
                      controller: name,
                      maxLength: 50,
                      decoration: const InputDecoration(
                          labelText: 'Nombre',
                          helperText: 'De 2 a 50 caracteres'),
                      validator: (value) =>
                          value == null || value.trim().length < 2
                              ? 'Escribe al menos 2 caracteres'
                              : null,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: timezone,
                      decoration:
                          const InputDecoration(labelText: 'Zona horaria'),
                      items: _timezones
                          .map((zone) =>
                              DropdownMenuItem(value: zone, child: Text(zone)))
                          .toList(),
                      onChanged: (value) {
                        if (value != null)
                          setDialogState(() => timezone = value);
                      },
                    ),
                  ]),
                ),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Cancelar')),
                  FilledButton(
                      onPressed: () {
                        if (formKey.currentState!.validate())
                          Navigator.pop(dialogContext, true);
                      },
                      child: const Text('Guardar')),
                ],
              )),
    );
    if (saved == true && mounted) {
      try {
        final token = await _storage.readAccessToken();
        if (token == null)
          throw Exception('Inicia sesión de nuevo para editar tu perfil.');
        final updated = await _auth.patchProfile(
            accessToken: token,
            displayName: name.text.trim(),
            timezone: timezone);
        setState(() => _profile = updated);
        _message('Perfil actualizado');
      } catch (error) {
        _message(apiErrorMessage(error));
      }
    }
    name.dispose();
  }

  Future<void> _logout() async {
    await sessionManager.logout();
    if (mounted) context.go('/login');
  }

  void _message(String value) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(value)));

  @override
  Widget build(BuildContext context) {
    if (_loading)
      return const Scaffold(
          body: Center(
              child: CircularProgressIndicator(
                  semanticsLabel: 'Cargando perfil')));
    if (_error != null) {
      return Scaffold(
          appBar: AppBar(title: const Text('Perfil')),
          body: Center(
              child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.cloud_off_outlined, size: 40),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar')),
            ]),
          )));
    }
    final profile = _profile!;
    final stats = _stats ?? const <String, dynamic>{};
    final unlocked =
        _achievements.where((item) => item['earned_at'] != null).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil'), actions: [
        IconButton(
            tooltip: 'Configuración',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings')),
      ]),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Card(
                  child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(children: [
                        CircleAvatar(
                            radius: 34,
                            child: Text(
                                (profile['display_name'] as String)
                                    .substring(0, 1)
                                    .toUpperCase(),
                                style:
                                    Theme.of(context).textTheme.headlineSmall)),
                        const SizedBox(height: 12),
                        Text(profile['display_name'] as String,
                            style: Theme.of(context).textTheme.headlineSmall,
                            textAlign: TextAlign.center),
                        const SizedBox(height: 4),
                        Text(profile['email'] as String,
                            textAlign: TextAlign.center),
                        const SizedBox(height: 4),
                        Text(profile['timezone'] as String,
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                            onPressed: _editProfile,
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Editar perfil')),
                      ]))),
              const SizedBox(height: 12),
              Text('Tu aprendizaje',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _StatCard(
                    label: 'Experiencia',
                    value: '${stats['xp'] ?? 0} XP',
                    icon: Icons.bolt),
                _StatCard(
                    label: 'Nivel',
                    value: '${stats['level'] ?? 'Aprendiz'}',
                    icon: Icons.school_outlined),
                _StatCard(
                    label: 'Vidas',
                    value: '${stats['lives'] ?? 0}/5',
                    icon: Icons.favorite_outline),
                _StatCard(
                    label: 'Racha',
                    value: '${stats['streak'] ?? 0} días',
                    icon: Icons.local_fire_department_outlined),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(
                    child: Text('Logros',
                        style: Theme.of(context).textTheme.titleLarge)),
                Text('$unlocked/${_achievements.length} desbloqueados',
                    style: Theme.of(context).textTheme.bodySmall),
              ]),
              const SizedBox(height: 8),
              if (_achievements.isEmpty)
                const Card(
                    child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Todavía no hay logros disponibles.')))
              else
                ..._achievements.map((raw) {
                  final achievement = raw as Map<String, dynamic>;
                  final earned = achievement['earned_at'] != null;
                  return Card(
                      child: ListTile(
                    leading: Icon(
                        earned ? Icons.emoji_events : Icons.lock_outline,
                        color: earned
                            ? Theme.of(context).colorScheme.primary
                            : null),
                    title: Text(achievement['title'] as String),
                    subtitle: Text(achievement['description'] as String),
                    trailing: earned
                        ? const Icon(Icons.check_circle_outline,
                            semanticLabel: 'Desbloqueado')
                        : null,
                    enabled: earned,
                  ));
                }),
              if (profile['role'] == 'admin') ...[
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                    onPressed: () => context.push('/admin'),
                    icon: const Icon(Icons.admin_panel_settings_outlined),
                    label: const Text('Administrar contenido')),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Cerrar sesión')),
            ]),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 164,
        child: Card(
            child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, semanticLabel: label),
                      const SizedBox(height: 8),
                      Text(value,
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(label, style: Theme.of(context).textTheme.bodySmall),
                    ]))),
      );
}
