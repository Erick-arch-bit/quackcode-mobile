import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/clients/learning_client.dart';
import '../../../../core/exceptions/api_error_message.dart';

class CourseDetailPage extends StatefulWidget {
  final String courseId;
  const CourseDetailPage({super.key, required this.courseId});

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  final LearningClient _client = LearningClient();
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _units = [];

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
      await _client.enrollCourse(courseId: widget.courseId);
      final units = await _client.getUnits(courseId: widget.courseId);
      if (!mounted) return;
      setState(() {
        _units = units.cast<Map<String, dynamic>>();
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
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tu ruta de aprendizaje')),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                          onPressed: _load, child: const Text('Reintentar')),
                    ]),
                  ))
                : _units.isEmpty
                    ? const Center(
                        child: Text('Este curso todavía no tiene lecciones.'))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
                        children: [
                          for (final unit in _units)
                            _UnitLearningPath(
                              unit: unit,
                              onLessonTap: (lessonId) =>
                                  context.push('/lesson/$lessonId'),
                            ),
                        ],
                      ),
      );
}

class _UnitLearningPath extends StatelessWidget {
  final Map<String, dynamic> unit;
  final ValueChanged<String> onLessonTap;

  const _UnitLearningPath({required this.unit, required this.onLessonTap});

  @override
  Widget build(BuildContext context) {
    final lessons =
        (unit['lessons'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F7D9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child:
                      const Icon(Icons.flag_rounded, color: Color(0xFF287D0A)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(unit['title'] as String? ?? 'Unidad',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900)),
                      Text('${lessons.length} lecciones',
                          style: TextStyle(color: colors.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (lessons.isEmpty)
              Text('Esta unidad aún no tiene lecciones.',
                  style: TextStyle(color: colors.onSurfaceVariant))
            else
              for (var index = 0; index < lessons.length; index++) ...[
                _LearningPathLesson(
                  lesson: lessons[index],
                  index: index,
                  onTap: onLessonTap,
                ),
                if (index < lessons.length - 1)
                  _PathConnector(fromLeft: index.isEven),
              ],
          ],
        ),
      ),
    );
  }
}

class _LearningPathLesson extends StatelessWidget {
  final Map<String, dynamic> lesson;
  final int index;
  final ValueChanged<String> onTap;

  const _LearningPathLesson({
    required this.lesson,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = lesson['status'] as String? ?? 'locked';
    final passed = status == 'passed';
    final locked = status == 'locked';
    final enabled = !locked;
    final icon = passed
        ? Icons.check_rounded
        : locked
            ? Icons.lock_rounded
            : Icons.play_arrow_rounded;
    final color = passed
        ? const Color(0xFF287D0A)
        : locked
            ? const Color(0xFF9AA69D)
            : const Color(0xFF3978D4);
    final label = passed
        ? 'Completada'
        : locked
            ? 'Bloqueada'
            : 'Disponible';
    final isLeft = index.isEven;

    return Align(
      alignment: isLeft ? Alignment.centerLeft : Alignment.centerRight,
      child: SizedBox(
        width: 145,
        child: Semantics(
          button: enabled,
          enabled: enabled,
          label: '${lesson['title'] ?? 'Lección'}, $label',
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: enabled ? () => onTap(lesson['id'] as String) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Column(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: passed
                          ? const Color(0xFFE6F7D9)
                          : locked
                              ? const Color(0xFFF0F2F0)
                              : const Color(0xFFE7F0FF),
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 3),
                    ),
                    child: Icon(icon, color: color, size: 32),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    lesson['title'] as String? ?? 'Lección',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(label,
                      style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PathConnector extends StatelessWidget {
  final bool fromLeft;
  const _PathConnector({required this.fromLeft});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 48,
        width: double.infinity,
        child: CustomPaint(
          painter: _PathConnectorPainter(
            fromLeft: fromLeft,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      );
}

class _PathConnectorPainter extends CustomPainter {
  final bool fromLeft;
  final Color color;
  const _PathConnectorPainter({required this.fromLeft, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final startX = fromLeft ? 72.0 : size.width - 72.0;
    final endX = fromLeft ? size.width - 72.0 : 72.0;
    final path = Path()
      ..moveTo(startX, 0)
      ..cubicTo(startX, 30, endX, 18, endX, size.height);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PathConnectorPainter oldDelegate) =>
      oldDelegate.fromLeft != fromLeft || oldDelegate.color != color;
}
