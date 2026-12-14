import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_tugas_pert11/main.dart';
import 'package:mobile_tugas_pert11/services/post_api.dart';

void main() {
  testWidgets('Tahap 4: memuat daftar post otomatis saat inisialisasi', (
    WidgetTester tester,
  ) async {
    final mockClient = MockClient((request) async {
      expect(request.url.path, '/posts');
      return http.Response(
        jsonEncode([
          {
            'id': 1,
            'userId': 1,
            'title': 'Judul Post Pertama',
            'body': 'Isi pertama',
          },
          {
            'id': 2,
            'userId': 1,
            'title': 'Judul Post Kedua',
            'body': 'Isi kedua',
          },
        ]),
        200,
      );
    });

    await tester.pumpWidget(PostApp(api: PostApi(client: mockClient)));
    await tester.pumpAndSettle();

    expect(find.text('Judul Post Pertama'), findsOneWidget);
    expect(find.text('Post ID 1'), findsOneWidget);
    expect(find.text('Judul Post Kedua'), findsOneWidget);
    expect(find.text('Post ID 2'), findsOneWidget);
  });
}
