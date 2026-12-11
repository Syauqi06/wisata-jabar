import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/services/api_service.dart';

void main() {
  testWidgets('shows app navigation and the empty category state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      JelajahJabarApp(
        apiService: ApiService(
          baseUrl: '',
          client: MockClient((_) async => http.Response('[]', 200)),
        ),
      ),
    );

    expect(find.text('Jelajah Jabar'), findsOneWidget);
    expect(find.text('Eksplorasi'), findsOneWidget);
    expect(find.text('Wilujeng sumping,'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    final screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(
      tester.getTopLeft(find.byType(NavigationBar)).dy,
      greaterThan(screenHeight * 0.75),
    );

    await tester.tap(find.text('Kategori'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Belum ada kategori dari MockAPI'),
      findsOneWidget,
    );
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
