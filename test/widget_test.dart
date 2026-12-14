import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_tugas_pert11/main.dart';
import 'package:mobile_tugas_pert11/services/post_api.dart';

void main() {
  testWidgets('Tahap 5: menampilkan loading lalu daftar post', (
    WidgetTester tester,
  ) async {
    final completer = Completer<http.Response>();
    final mockClient = MockClient((_) => completer.future);

    await tester.pumpWidget(PostApp(api: PostApi(client: mockClient)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Memuat daftar post...'), findsOneWidget);

    completer.complete(
      http.Response(
        jsonEncode([
          {'id': 1, 'userId': 1, 'title': 'Post Pertama', 'body': 'Isi satu'},
        ]),
        200,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Post Pertama'), findsOneWidget);
  });

  testWidgets('Tahap 5: menampilkan error dan pulih saat Coba Lagi ditekan', (
    WidgetTester tester,
  ) async {
    var attempt = 0;
    final mockClient = MockClient((_) async {
      attempt++;
      if (attempt == 1) {
        return http.Response('Server Error', 500);
      }
      return http.Response(
        jsonEncode([
          {'id': 1, 'userId': 1, 'title': 'Data Pulih', 'body': 'Berhasil'},
        ]),
        200,
      );
    });

    await tester.pumpWidget(PostApp(api: PostApi(client: mockClient)));
    await tester.pumpAndSettle();

    expect(find.text('Gagal mengambil data'), findsOneWidget);
    expect(find.textContaining('Status HTTP 500'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Data Pulih'), findsOneWidget);
  });
}
