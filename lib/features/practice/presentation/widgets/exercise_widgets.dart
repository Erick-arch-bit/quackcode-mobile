/// Widgets de los 8 tipos de ejercicio declarativo.
/// Cada widget renderiza según el type y devuelve la respuesta del usuario.
import 'package:flutter/material.dart';

/// Base para una respuesta seleccionada.
abstract class ExerciseAnswer {}

/// Una opción (string).
class SingleAnswer extends ExerciseAnswer {
  final String value;
  SingleAnswer(this.value);
}

/// Respuesta booleana para que true_false conserve el tipo del contrato API.
class BooleanAnswer extends ExerciseAnswer {
  final bool value;
  BooleanAnswer(this.value);
}

/// Lista de opciones (string[]).
class ListAnswer extends ExerciseAnswer {
  final List<String> values;
  ListAnswer(this.values);
}

/// Mapa leftId -> rightId.
class PairsAnswer extends ExerciseAnswer {
  final Map<String, String> pairs;
  PairsAnswer(this.pairs);
}

/// ---------- single_choice / predict_output / find_error / fill_choice ----------
class SingleChoiceWidget extends StatefulWidget {
  final List<Map<String, dynamic>> options;
  final ValueChanged<String> onSelected;
  const SingleChoiceWidget(
      {super.key, required this.options, required this.onSelected});
  @override
  State<SingleChoiceWidget> createState() => _SingleChoiceWidgetState();
}

class _SingleChoiceWidgetState extends State<SingleChoiceWidget> {
  String? _selected;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widget.options.map((opt) {
        final id = opt['id'] as String;
        final selected = _selected == id;
        return ListTile(
          leading: Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? Theme.of(context).colorScheme.primary : null),
          title: Text(opt['text'] as String),
          selected: selected,
          onTap: () => setState(() {
            _selected = id;
            widget.onSelected(id);
          }),
        );
      }).toList(),
    );
  }
}

/// ---------- true_false ----------
class TrueFalseWidget extends StatefulWidget {
  final ValueChanged<bool> onSelected;
  const TrueFalseWidget({super.key, required this.onSelected});
  @override
  State<TrueFalseWidget> createState() => _TrueFalseWidgetState();
}

class _TrueFalseWidgetState extends State<TrueFalseWidget> {
  bool? _selected;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Icon(
              _selected == true
                  ? Icons.check_box
                  : Icons.check_box_outline_blank,
              color: _selected == true
                  ? Theme.of(context).colorScheme.primary
                  : null),
          title: const Text('Verdadero'),
          onTap: () => setState(() {
            _selected = true;
            widget.onSelected(true);
          }),
        ),
        ListTile(
          leading: Icon(
              _selected == false
                  ? Icons.check_box
                  : Icons.check_box_outline_blank,
              color: _selected == false
                  ? Theme.of(context).colorScheme.primary
                  : null),
          title: const Text('Falso'),
          onTap: () => setState(() {
            _selected = false;
            widget.onSelected(false);
          }),
        ),
      ],
    );
  }
}

/// ---------- fill_choice ----------
class FillChoiceWidget extends StatefulWidget {
  final List<Map<String, dynamic>> options;
  final ValueChanged<String> onSelected;
  const FillChoiceWidget(
      {super.key, required this.options, required this.onSelected});
  @override
  State<FillChoiceWidget> createState() => _FillChoiceWidgetState();
}

class _FillChoiceWidgetState extends State<FillChoiceWidget> {
  String? _selected;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widget.options.map((opt) {
        final id = opt['id'] as String;
        final selected = _selected == id;
        return ListTile(
          leading: Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? Theme.of(context).colorScheme.primary : null),
          title: Text(opt['text'] as String),
          selected: selected,
          onTap: () => setState(() {
            _selected = id;
            widget.onSelected(id);
          }),
        );
      }).toList(),
    );
  }
}

/// ---------- order_code ----------
class OrderCodeWidget extends StatefulWidget {
  final List<Map<String, dynamic>> blocks;
  final ValueChanged<List<String>> onOrdered;
  const OrderCodeWidget(
      {super.key, required this.blocks, required this.onOrdered});
  @override
  State<OrderCodeWidget> createState() => _OrderCodeWidgetState();
}

class _OrderCodeWidgetState extends State<OrderCodeWidget> {
  late List<Map<String, dynamic>> _ordered;

  @override
  void initState() {
    super.initState();
    _ordered = List.of(widget.blocks);
  }

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      itemCount: _ordered.length,
      itemBuilder: (context, index) {
        final b = _ordered[index];
        return ListTile(
          key: ValueKey(b['id']),
          leading: const Icon(Icons.drag_handle),
          title: Text(b['text'] as String),
        );
      },
      // onReorderItem is newer than the Flutter 3.16 minimum in pubspec.yaml.
      // ignore: deprecated_member_use
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (newIndex > oldIndex) newIndex -= 1;
          final item = _ordered.removeAt(oldIndex);
          _ordered.insert(newIndex, item);
          widget.onOrdered(_ordered.map((b) => b['id'] as String).toList());
        });
      },
    );
  }
}

/// ---------- predict_output ----------
class PredictOutputWidget extends StatefulWidget {
  final List<Map<String, dynamic>> options;
  final ValueChanged<String> onSelected;
  const PredictOutputWidget(
      {super.key, required this.options, required this.onSelected});
  @override
  State<PredictOutputWidget> createState() => _PredictOutputWidgetState();
}

class _PredictOutputWidgetState extends State<PredictOutputWidget> {
  String? _selected;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widget.options.map((opt) {
        final id = opt['id'] as String;
        final selected = _selected == id;
        return ListTile(
          leading: Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? Theme.of(context).colorScheme.primary : null),
          title: Text(opt['text'] as String),
          selected: selected,
          onTap: () => setState(() {
            _selected = id;
            widget.onSelected(id);
          }),
        );
      }).toList(),
    );
  }
}

/// ---------- find_error ----------
class FindErrorWidget extends StatefulWidget {
  final List<Map<String, dynamic>> options;
  final ValueChanged<String> onSelected;
  const FindErrorWidget(
      {super.key, required this.options, required this.onSelected});
  @override
  State<FindErrorWidget> createState() => _FindErrorWidgetState();
}

class _FindErrorWidgetState extends State<FindErrorWidget> {
  String? _selected;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widget.options.map((opt) {
        final id = opt['id'] as String;
        final selected = _selected == id;
        return ListTile(
          leading: Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? Theme.of(context).colorScheme.primary : null),
          title: Text(opt['text'] as String),
          selected: selected,
          onTap: () => setState(() {
            _selected = id;
            widget.onSelected(id);
          }),
        );
      }).toList(),
    );
  }
}

/// ---------- match_pairs ----------
class MatchPairsWidget extends StatefulWidget {
  final List<Map<String, dynamic>> left;
  final List<Map<String, dynamic>> right;
  final ValueChanged<Map<String, String>> onPairs;
  const MatchPairsWidget({
    super.key,
    required this.left,
    required this.right,
    required this.onPairs,
  });
  @override
  State<MatchPairsWidget> createState() => _MatchPairsWidgetState();
}

class _MatchPairsWidgetState extends State<MatchPairsWidget> {
  final Map<String, String> _pairs = {};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widget.left.map((l) {
        final id = l['id'] as String;
        final paired = _pairs[id];
        final rightItem = paired != null
            ? widget.right.firstWhere((r) => r['id'] == paired)
            : null;
        return ListTile(
          title: Text(l['text'] as String),
          subtitle: paired != null && rightItem != null
              ? Text('→ ${rightItem['text']}',
                  style: const TextStyle(fontSize: 12))
              : null,
          trailing: DropdownButton<String?>(
            value: paired,
            items: [
              const DropdownMenuItem<String?>(
                  value: null, child: Text('Seleccionar')),
              ...widget.right.map((r) => DropdownMenuItem<String?>(
                    value: r['id'] as String,
                    child: Text(r['text'] as String),
                  )),
            ],
            onChanged: (v) {
              if (v == null) {
                _pairs.remove(id);
              } else {
                _pairs[id] = v;
              }
              widget.onPairs(Map.of(_pairs));
            },
          ),
        );
      }).toList(),
    );
  }
}

/// ---------- multiple_choice ----------
class MultipleChoiceWidget extends StatefulWidget {
  final List<Map<String, dynamic>> options;
  final ValueChanged<List<String>> onSelected;
  const MultipleChoiceWidget(
      {super.key, required this.options, required this.onSelected});
  @override
  State<MultipleChoiceWidget> createState() => _MultipleChoiceWidgetState();
}

class _MultipleChoiceWidgetState extends State<MultipleChoiceWidget> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widget.options.map((opt) {
        final id = opt['id'] as String;
        final selected = _selected.contains(id);
        return CheckboxListTile(
          value: selected,
          title: Text(opt['text'] as String),
          onChanged: (v) {
            setState(() {
              if (v == true)
                _selected.add(id);
              else
                _selected.remove(id);
            });
            widget.onSelected(List.of(_selected));
          },
        );
      }).toList(),
    );
  }
}

/// ---------- Dispatcher según tipo ----------
class ExerciseWidget extends StatefulWidget {
  final Map<String, dynamic> payload;
  final String type;
  final ValueChanged<ExerciseAnswer> onAnswer;
  const ExerciseWidget({
    super.key,
    required this.payload,
    required this.type,
    required this.onAnswer,
  });

  @override
  State<ExerciseWidget> createState() => _ExerciseWidgetState();
}

class _ExerciseWidgetState extends State<ExerciseWidget> {
  @override
  Widget build(BuildContext context) {
    switch (widget.type) {
      case 'single_choice':
      case 'predict_output':
      case 'find_error':
      case 'fill_choice':
        return SingleChoiceWidget(
          options:
              List<Map<String, dynamic>>.from(widget.payload['options'] ?? []),
          onSelected: (v) => widget.onAnswer(SingleAnswer(v)),
        );
      case 'true_false':
        return TrueFalseWidget(
          onSelected: (v) => widget.onAnswer(BooleanAnswer(v)),
        );
      case 'order_code':
        return OrderCodeWidget(
          blocks:
              List<Map<String, dynamic>>.from(widget.payload['blocks'] ?? []),
          onOrdered: (v) => widget.onAnswer(ListAnswer(v)),
        );
      case 'match_pairs':
        return MatchPairsWidget(
          left: List<Map<String, dynamic>>.from(widget.payload['left'] ?? []),
          right: List<Map<String, dynamic>>.from(widget.payload['right'] ?? []),
          onPairs: (v) => widget.onAnswer(PairsAnswer(v)),
        );
      case 'multiple_choice':
        return MultipleChoiceWidget(
          options:
              List<Map<String, dynamic>>.from(widget.payload['options'] ?? []),
          onSelected: (v) => widget.onAnswer(ListAnswer(v)),
        );
      default:
        return const Center(
            child: Text('Tipo de ejercicio no soportado en esta versión'));
    }
  }
}

/// ---------- Código monoespaciado ----------
class CodeBlock extends StatelessWidget {
  final String? code;
  const CodeBlock({super.key, this.code});
  @override
  Widget build(BuildContext context) {
    if (code == null || code!.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SelectableText(
        code!,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
      ),
    );
  }
}
