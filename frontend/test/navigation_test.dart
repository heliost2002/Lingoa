import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingora_frontend/main.dart';

void main() {
  testWidgets('tap Learn should open lesson list page', (tester) async {
    await tester.pumpWidget(const LingoraApp());
    expect(find.text('Lesson list'), findsNothing);

    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Lesson list'), findsOneWidget);
  });
}
