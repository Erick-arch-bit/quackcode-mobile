import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quackcode_mobile/features/practice/presentation/widgets/exercise_widgets.dart';

void main() {
  testWidgets('true_false emits a boolean answer', (tester) async {
    ExerciseAnswer? answer;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ExerciseWidget(
          type: 'true_false',
          payload: const {},
          onAnswer: (value) => answer = value,
        ),
      ),
    ));

    await tester.tap(find.text('Verdadero'));

    expect(answer, isA<BooleanAnswer>());
    expect((answer as BooleanAnswer).value, isTrue);
  });
}
