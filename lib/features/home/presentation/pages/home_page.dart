import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('QuackCode'),
          actions: [
            IconButton(
                tooltip: 'Mi perfil',
                onPressed: () => context.go('/profile'),
                icon: const Icon(Icons.account_circle_outlined)),
          ],
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text('¿Qué quieres aprender hoy?',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text('Continúa tu ruta o consulta tus materiales de estudio.',
              style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 20),
          _HomeAction(
            icon: Icons.school_outlined,
            title: 'Explorar cursos',
            detail: 'Fundamentos de programación y Python',
            onTap: () => context.push('/courses'),
          ),
          _HomeAction(
            icon: Icons.menu_book_outlined,
            title: 'Biblioteca de conceptos',
            detail: 'Busca definiciones y ejemplos',
            onTap: () => context.push('/library'),
          ),
          _HomeAction(
            icon: Icons.sticky_note_2_outlined,
            title: 'Mis apuntes',
            detail: 'Crea y organiza tus notas personales',
            onTap: () => context.push('/notes'),
          ),
          _HomeAction(
            icon: Icons.person_outline,
            title: 'Perfil y logros',
            detail: 'Revisa tu avance y configura tu cuenta',
            onTap: () => context.push('/profile'),
          ),
        ]),
      );
}

class _HomeAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;
  const _HomeAction(
      {required this.icon,
      required this.title,
      required this.detail,
      required this.onTap});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          minVerticalPadding: 16,
          leading: Icon(icon, size: 28, semanticLabel: title),
          title: Text(title),
          subtitle: Text(detail),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}
