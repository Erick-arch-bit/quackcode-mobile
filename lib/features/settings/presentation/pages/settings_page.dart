import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Configuración')),
        body: AnimatedBuilder(
          animation: themeController,
          builder: (context, _) =>
              ListView(padding: const EdgeInsets.all(16), children: [
            Text('Apariencia', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Card(
                child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Tema'),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<ThemeMode>(
                            initialValue: themeController.mode,
                            decoration: const InputDecoration(
                                labelText: 'Preferencia de tema',
                                border: OutlineInputBorder()),
                            items: const [
                              DropdownMenuItem(
                                  value: ThemeMode.system,
                                  child: Text('Usar tema del dispositivo')),
                              DropdownMenuItem(
                                  value: ThemeMode.light, child: Text('Claro')),
                              DropdownMenuItem(
                                  value: ThemeMode.dark, child: Text('Oscuro')),
                            ],
                            onChanged: (mode) {
                              if (mode != null) themeController.setMode(mode);
                            },
                          ),
                        ]))),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.sticky_note_2_outlined),
              title: const Text('Mis apuntes'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/notes'),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('Biblioteca de conceptos'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/library'),
            ),
            const Divider(height: 32),
            OutlinedButton.icon(
              onPressed: () async {
                await sessionManager.logout();
                if (context.mounted) context.go('/login');
              },
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
            ),
          ]),
        ),
      );
}
