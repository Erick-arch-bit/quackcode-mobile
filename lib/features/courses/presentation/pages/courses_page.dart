/// Pantalla de catálogo de cursos.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/clients/learning_client.dart';
import '../../../../core/exceptions/api_error_message.dart';

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});
  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  final LearningClient _client = LearningClient();
  List<Map<String, dynamic>> _courses = [];
  bool _loading = true;
  String? _error;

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
      final courses = await _client.getCourses();
      if (!mounted) return;
      setState(() {
        _courses = courses.cast<Map<String, dynamic>>();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cursos')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF58CC02),
                borderRadius: BorderRadius.circular(24),
                border: const Border(
                  bottom: BorderSide(color: Color(0xFF46A302), width: 5),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'APRENDE A TU RITMO',
                          style: TextStyle(
                            color: Color(0xFF287D0A),
                            fontSize: 11,
                            letterSpacing: .8,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'Elige tu próxima aventura',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                color: Colors.white,
                                height: 1.05,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Lecciones cortas, práctica y feedback al instante.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .94),
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.rocket_launch_rounded,
                      color: Colors.white, size: 42),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Tus rutas',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _CourseMessage(
                message: _error!,
                action: 'Reintentar',
                onPressed: _load,
              )
            else if (_courses.isEmpty)
              const _CourseMessage(
                message: 'Todavía no hay cursos publicados. Vuelve pronto.',
              )
            else
              for (final course in _courses)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _CourseCard(
                    course: course,
                    onTap: () => context.push('/courses/${course['id']}'),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final Map<String, dynamic> course;
  final VoidCallback onTap;

  const _CourseCard({required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final language =
        (course['language'] as String? ?? 'programación').toUpperCase();
    final description = course['description'] as String?;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F7D9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.terminal_rounded,
                        color: Color(0xFF287D0A), size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      course['title'] as String? ?? 'Curso',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: Color(0xFF6C7C70)),
                ],
              ),
              if (description != null && description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(color: Color(0xFF59695D), height: 1.35),
                ),
              ],
              const SizedBox(height: 15),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F6EF),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      language,
                      style: const TextStyle(
                        color: Color(0xFF287D0A),
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .4,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'Ver ruta',
                    style: TextStyle(
                        color: Color(0xFF287D0A), fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_rounded,
                      size: 17, color: Color(0xFF287D0A)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CourseMessage extends StatelessWidget {
  final String message;
  final String? action;
  final VoidCallback? onPressed;

  const _CourseMessage({required this.message, this.action, this.onPressed});

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.menu_book_rounded,
                  size: 34, color: Color(0xFF287D0A)),
              const SizedBox(height: 10),
              Text(message, textAlign: TextAlign.center),
              if (action != null) ...[
                const SizedBox(height: 10),
                TextButton(onPressed: onPressed, child: Text(action!)),
              ],
            ],
          ),
        ),
      );
}
