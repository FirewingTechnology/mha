import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mental_health_flutter/main.dart';

void main() {
  testWidgets('App smoke test with ProviderScope', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MyApp(),
      ),
    );

    // Verify app widget renders
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}

