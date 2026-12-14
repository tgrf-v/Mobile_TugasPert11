import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_tugas_pert11/main.dart';
import 'package:mobile_tugas_pert11/services/post_api.dart';

void main() {
  testWidgets('Tahap 3: mengambil satu post saat FAB ditekan', (
    WidgetTester tester,
  ) async {
    final mockClient = MockClient((request) async {
      expect(request.url.path, '/posts/1');
      return http.Response(
        jsonEncode({
          'id': 1,
          'userId': 1,
          'title': 'sunt aut facere repellat provident',
          'body': 'quia et suscipit',
        }),
        200,
      );
    });

    await tester.pumpWidget(PostApp(api: PostApi(client: mockClient)));
    expect(find.text('Tekan tombol untuk mengambil satu post'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.download));
    await tester.pumpAndSettle();

    expect(find.text('1 - sunt aut facere repellat provident'), findsOneWidget);
  });
}
