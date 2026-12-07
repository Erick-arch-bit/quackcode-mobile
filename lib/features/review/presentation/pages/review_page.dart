import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/clients/learning_client.dart';
import '../../../../core/exceptions/api_error_message.dart';
import '../../data/datasources/review_remote_datasource.dart';
import '../../data/repositories/review_repository_impl.dart';
import '../../domain/entities/review_item_entity.dart';
import '../../application/usecases/review_usecases.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  late final _getReview = GetReviewUseCase(
    ReviewRepositoryImpl(
      remote: ReviewRemoteDataSource(client: LearningClient()),
    ),
  );
  List<ReviewItemEntity> _items = [];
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
      final items = await _getReview();
      if (!mounted) return;
      setState(() {
        _items = items;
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
        appBar: AppBar(title: const Text('Repaso de errores')),
        body: RefreshIndicator(
          onRefresh: _load,
          child: _loading
              ? ListView(children: const [
                  SizedBox(height: 220),
                  Center(child: CircularProgressIndicator()),
                ])
              : _error != null
                  ? ListView(children: [
                      const SizedBox(height: 90),
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(children: [
                          const Icon(Icons.cloud_off_outlined, size: 42),
                          const SizedBox(height: 12),
                          Text(_error!, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _load,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reintentar'),
                          ),
                        ]),
                      ),
                    ])
                  : _items.isEmpty
                      ? ListView(children: const [
                          SizedBox(height: 110),
                          Icon(Icons.check_circle_outline,
                              size: 54, color: Color(0xFF58A829)),
                          SizedBox(height: 12),
                          Center(
                              child: Text(
                                  '¡Todo al día! No tienes errores pendientes.',
                                  textAlign: TextAlign.center)),
                        ])
                      : ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            Text(
                              'Practiquemos lo que quieres reforzar.',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 16),
                            for (final group in _groupByLesson(_items).entries)
                              Card(
                                margin: const EdgeInsets.only(bottom: 14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          16, 16, 16, 8),
                                      child: Row(children: [
                                        const Icon(Icons.refresh_rounded,
                                            color: Color(0xFF3978D4)),
                                        const SizedBox(width: 9),
                                        Expanded(
                                          child: Text(
                                              group.value.first.lessonTitle,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 16)),
                                        ),
                                        Text('${group.value.length}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w800)),
                                      ]),
                                    ),
                                    for (final item in group.value)
                                      ListTile(
                                        title: Text(item.prompt,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis),
                                        subtitle: Text(
                                            'Error del ${MaterialLocalizations.of(context).formatShortDate(item.missedAt)}'),
                                        trailing: const Icon(
                                            Icons.play_circle_fill_rounded,
                                            color: Color(0xFF58A829),
                                            size: 30),
                                        onTap: () => context.push(
                                            '/practice/${item.lessonId}?mode=review'),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
        ),
      );

  Map<String, List<ReviewItemEntity>> _groupByLesson(
      List<ReviewItemEntity> items) {
    final groups = <String, List<ReviewItemEntity>>{};
    for (final item in items) {
      groups.putIfAbsent(item.lessonId, () => []).add(item);
    }
    return groups;
  }
}
