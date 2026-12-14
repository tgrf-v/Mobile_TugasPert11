import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_tugas_pert11/main.dart';
import 'package:mobile_tugas_pert11/services/post_api.dart';

void main() {
  final samplePosts = [
    {
      'id': 1,
      'userId': 1,
      'title': 'Belajar Flutter API',
      'body': 'Membahas metode HTTP GET dan JSON',
    },
    {
      'id': 2,
      'userId': 2,
      'title': 'Parsing JSON Dart',
      'body': 'Menggunakan factory constructor Post.fromJson',
    },
  ];

  testWidgets('Tahap 6: filter pencarian, filter user, detail, dan empty state', (
    WidgetTester tester,
  ) async {
    final mockClient = MockClient(
      (_) async => http.Response(jsonEncode(samplePosts), 200),
    );

    await tester.pumpWidget(PostApp(api: PostApi(client: mockClient)));
    await tester.pumpAndSettle();

    expect(find.text('2 / 2 data'), findsOneWidget);
    expect(find.text('Belajar Flutter API'), findsOneWidget);
    expect(find.text('Parsing JSON Dart'), findsOneWidget);

    // Filter teks
    await tester.enterText(find.byType(TextField), 'flutter');
    await tester.pumpAndSettle();
    expect(find.text('1 / 2 data'), findsOneWidget);
    expect(find.text('Belajar Flutter API'), findsOneWidget);
    expect(find.text('Parsing JSON Dart'), findsNothing);

    // Buka detail dialog
    await tester.tap(find.text('Belajar Flutter API'));
    await tester.pumpAndSettle();
    expect(find.text('Post #1'), findsOneWidget);
    expect(find.text('Membahas metode HTTP GET dan JSON'), findsOneWidget);

    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Post #1'), findsNothing);

    // Hasil kosong dan reset
    await tester.enterText(find.byType(TextField), 'tidak-ada-kecocokan');
    await tester.pumpAndSettle();
    expect(find.text('0 / 2 data'), findsOneWidget);
    expect(find.text('Tidak ada data yang cocok'), findsOneWidget);

    await tester.tap(find.text('Reset Filter'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2 data'), findsOneWidget);
  });
}
