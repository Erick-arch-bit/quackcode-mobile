import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/clients/learning_client.dart';
import '../../../../core/exceptions/api_error_message.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _client = LearningClient();
  Map<String, dynamic>? _stats;
  List<Map<String, dynamic>> _courses = [];
  bool _loading = true;
  String? _error;
  String? _statsError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _statsError = null;
    });
    try {
      String? statsError;
      final statsFuture = _client.getStats().then<dynamic>(
        (value) => value,
        onError: (Object error) {
          statsError = apiErrorMessage(error);
          return null;
        },
      );
      final coursesFuture = _client.getCourses(limit: 3);
      final results = await Future.wait<dynamic>([statsFuture, coursesFuture]);
      if (!mounted) return;
      setState(() {
        _stats = results[0] as Map<String, dynamic>?;
        _courses = (results[1] as List<dynamic>).cast<Map<String, dynamic>>();
        _statsError = statsError;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = apiErrorMessage(error);
        _loading = false;
      });
    }
  }

  int _number(String key, [int fallback = 0]) {
    final value = _stats?[key];
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  String _stat(String key) => _stats == null ? '—' : '${_stats![key] ?? '0'}';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('QuackCode'),
        actions: [
          _StatPill(
              icon: Icons.local_fire_department,
              label: _stat('streak'),
              color: const Color(0xFFE98918)),
          const SizedBox(width: 8),
          _StatPill(
              icon: Icons.favorite,
              label: _stats == null ? '—' : _stat('lives'),
              color: const Color(0xFFE84B63)),
          const SizedBox(width: 12),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF58CC02),
                borderRadius: BorderRadius.circular(24),
                border: const Border(
                    bottom: BorderSide(color: Color(0xFF46A302), width: 5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tu próxima lección',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: .9),
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        const Text('Un paso más\ny ya lo tienes.',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 25,
                                height: 1.08,
                                fontWeight: FontWeight.w900)),
                        const SizedBox(height: 17),
                        FilledButton.tonalIcon(
                          onPressed: () => context.push('/courses'),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Seguir aprendiendo'),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF287D0A),
                            minimumSize: const Size(48, 48),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  const _DuckBadge(),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                    child: _ProgressCard(
                        icon: Icons.bolt,
                        title: 'Experiencia',
                        value: _stats == null ? '—' : '${_number('xp')}',
                        tint: const Color(0xFFFFF1C2),
                        iconColor: const Color(0xFFE5A500))),
                const SizedBox(width: 12),
                Expanded(
                    child: _ProgressCard(
                        icon: Icons.stairs_rounded,
                        title: 'Nivel',
                        value: _stats?['level']?.toString() ?? '—',
                        tint: const Color(0xFFE6F0FF),
                        iconColor: const Color(0xFF3978D4))),
              ],
            ),
            if (_statsError != null) ...[
              const SizedBox(height: 8),
              Text('Estadísticas: $_statsError',
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 13)),
            ],
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(
                    child: Text('Tu camino',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: colors.onSurface))),
                TextButton(
                    onPressed: () => context.push('/courses'),
                    child: const Text('Ver cursos')),
              ],
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(child: CircularProgressIndicator()))
            else if (_error != null)
              _MessageCard(
                  message: _error!, action: 'Reintentar', onPressed: _load)
            else if (_courses.isEmpty)
              _MessageCard(
                  message:
                      'Aún no hay cursos publicados. Vuelve pronto para empezar tu ruta.')
            else ...[
              for (var i = 0; i < _courses.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _CoursePathCard(
                    course: _courses[i],
                    number: i + 1,
                    onTap: () => context.push('/courses/${_courses[i]['id']}'),
                  ),
                ),
            ],
            const SizedBox(height: 12),
            Text('Tus herramientas',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                    child: _ToolCard(
                        icon: Icons.sticky_note_2_rounded,
                        title: 'Apuntes',
                        color: const Color(0xFF3478D4),
                        onTap: () => context.push('/notes'))),
                const SizedBox(width: 12),
                Expanded(
                    child: _ToolCard(
                        icon: Icons.menu_book_rounded,
                        title: 'Biblioteca',
                        color: const Color(0xFF8E5CC2),
                        onTap: () => context.push('/library'))),
              ],
            ),
            const SizedBox(height: 12),
            _ToolCard(
              icon: Icons.refresh_rounded,
              title: 'Repasar errores',
              color: const Color(0xFFE98918),
              onTap: () => context.push('/review'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _StatPill(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE1EADF))),
        child: Row(children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w900))
        ]),
      );
}

class _DuckBadge extends StatelessWidget {
  const _DuckBadge();

  @override
  Widget build(BuildContext context) => Container(
        width: 82,
        height: 82,
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .22), shape: BoxShape.circle),
        child: const Icon(Icons.terminal_rounded,
            color: Colors.white,
            size: 45,
            semanticLabel: 'Aprendizaje de programación'),
      );
}

class _ProgressCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color tint;
  final Color iconColor;
  const _ProgressCard(
      {required this.icon,
      required this.title,
      required this.value,
      required this.tint,
      required this.iconColor});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE1EADF))),
        child: Row(children: [
          Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: tint, borderRadius: BorderRadius.circular(13)),
              child: Icon(icon, color: iconColor)),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
                Text(value,
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w900))
              ])),
        ]),
      );
}

class _CoursePathCard extends StatelessWidget {
  final Map<String, dynamic> course;
  final int number;
  final VoidCallback onTap;
  const _CoursePathCard(
      {required this.course, required this.number, required this.onTap});

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                      color: const Color(0xFFE6F7D9),
                      borderRadius: BorderRadius.circular(17)),
                  child: Center(
                      child: Text('$number',
                          style: const TextStyle(
                              color: Color(0xFF287D0A),
                              fontWeight: FontWeight.w900,
                              fontSize: 21)))),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(course['title'] as String? ?? 'Curso',
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text('Toca para continuar tu ruta',
                        style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant))
                  ])),
              const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            ]),
          ),
        ),
      );
}

class _ToolCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;
  const _ToolCard(
      {required this.icon,
      required this.title,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Icon(icon, color: color, size: 25),
                  const SizedBox(width: 9),
                  Expanded(
                      child: Text(title,
                          style: const TextStyle(fontWeight: FontWeight.w800))),
                  const Icon(Icons.chevron_right)
                ]))),
      );
}

class _MessageCard extends StatelessWidget {
  final String message;
  final String? action;
  final VoidCallback? onPressed;
  const _MessageCard({required this.message, this.action, this.onPressed});

  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(children: [
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[
              const SizedBox(height: 8),
              TextButton(onPressed: onPressed, child: Text(action!))
            ]
          ])));
}
