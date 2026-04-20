import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumina_editor/main.dart';

void main() {
  testWidgets('Lumina App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const LuminaApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
