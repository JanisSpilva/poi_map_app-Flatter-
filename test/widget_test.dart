import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:history_app/main.dart';

void main() {
  testWidgets('Map screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const PoiMapApp());

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}