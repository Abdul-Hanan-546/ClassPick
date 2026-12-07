import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:class_pick/main.dart';

void main() {
  testWidgets('ClassPick app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const ClassPickApp());
    expect(find.byType(MaterialApp), findsOneWidget);

    // Remove the app and let the splash screen's timer finish.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  });
}
