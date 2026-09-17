import 'package:contrapp/common_tiles/custom_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('integer fields accept only non-negative whole numbers',
      (tester) async {
    int? value;
    await tester.pumpWidget(
      _testApp(
        CustomFormField<int>(
          color: Colors.blue,
          icon: Icons.numbers,
          textSize: 20,
          initValue: 1,
          onChanged: (newValue) => value = newValue,
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), '-4');
    expect(value, 0);
    await tester.enterText(find.byType(TextFormField), '3.5');
    expect(value, 0);
    await tester.enterText(find.byType(TextFormField), '8');
    expect(value, 8);
  });

  testWidgets('decimal fields accept comma and clamp negative values',
      (tester) async {
    double? value;
    await tester.pumpWidget(
      _testApp(
        CustomFormField<double>(
          color: Colors.green,
          icon: Icons.euro,
          textSize: 20,
          initValue: 0,
          onChanged: (newValue) => value = newValue,
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), '12,75');
    expect(value, 12.75);
    await tester.enterText(find.byType(TextFormField), '-2,5');
    expect(value, 0);
  });

  testWidgets('externally supplied controller is not disposed by the field',
      (tester) async {
    final controller = TextEditingController(text: 'initial');

    await tester.pumpWidget(
      _testApp(
        CustomFormField<String>(
          color: Colors.purple,
          icon: Icons.text_fields,
          textSize: 20,
          initValue: 'initial',
          controller: controller,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpWidget(const SizedBox());

    controller.text = 'still usable';
    expect(controller.text, 'still usable');
    controller.dispose();
  });
}

Widget _testApp(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}
