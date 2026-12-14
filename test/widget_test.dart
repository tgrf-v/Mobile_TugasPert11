import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_tugas_pert11/main.dart';
import 'package:mobile_tugas_pert11/models/post.dart';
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
    {
      'id': 3,
      'userId': 2,
      'title': 'Penanganan Error Jaringan',
      'body': 'Menampilkan status HTTP 404 dan tombol coba lagi',
    },
  ];

  group('Unit Test Model dan Layanan API', () {
    test('Post.fromJson mengonversi tipe num ke int dengan aman', () {
      final post = Post.fromJson({
        'id': 10.0,
        'userId': 2.0,
        'title': 'Judul Uji',
        'body': 'Isi Uji',
      });

      expect(post.id, 10);
      expect(post.userId, 2);
      expect(post.title, 'Judul Uji');
      expect(post.body, 'Isi Uji');
    });

    test('PostApi.fetchPosts melempar FormatException jika respons bukan array', () async {
      final mockClient = MockClient(
        (_) async => http.Response(jsonEncode({'message': 'bukan list'}), 200),
      );
      final api = PostApi(client: mockClient);

      expect(
        () => api.fetchPosts(),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('Widget Test Matriks Pengujian Tahap 8', () {
    testWidgets('1. Menampilkan indikator loading saat permintaan berjalan', (
      WidgetTester tester,
    ) async {
      final completer = Completer<http.Response>();
      final mockClient = MockClient((_) => completer.future);

      await tester.pumpWidget(PostApp(api: PostApi(client: mockClient)));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Memuat daftar post...'), findsOneWidget);

      completer.complete(http.Response(jsonEncode(samplePosts), 200));
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('2. Memuat daftar post dan penghitung jumlah data', (
      WidgetTester tester,
    ) async {
      final mockClient = MockClient(
        (_) async => http.Response(jsonEncode(samplePosts), 200),
      );

      await tester.pumpWidget(PostApp(api: PostApi(client: mockClient)));
      await tester.pumpAndSettle();

      expect(find.text('3 / 3 data'), findsOneWidget);
      expect(find.text('Belajar Flutter API'), findsOneWidget);
      expect(find.text('Parsing JSON Dart'), findsOneWidget);
      expect(find.text('Penanganan Error Jaringan'), findsOneWidget);
    });

    testWidgets('3. Pencarian case-insensitive dan filter User ID bekerja bersamaan', (
      WidgetTester tester,
    ) async {
      final mockClient = MockClient(
        (_) async => http.Response(jsonEncode(samplePosts), 200),
      );

      await tester.pumpWidget(PostApp(api: PostApi(client: mockClient)));
      await tester.pumpAndSettle();

      // Pencarian berdasarkan isi body (case-insensitive)
      await tester.enterText(find.byType(TextField), 'FACTORY');
      await tester.pumpAndSettle();
      expect(find.text('1 / 3 data'), findsOneWidget);
      expect(find.text('Parsing JSON Dart'), findsOneWidget);

      // Bersihkan kata kunci lewat tombol close
      await tester.tap(find.byTooltip('Hapus kata kunci'));
      await tester.pumpAndSettle();
      expect(find.text('3 / 3 data'), findsOneWidget);

      // Filter berdasarkan Dropdown User ID = 2
      await tester.tap(find.text('Semua'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2').last);
      await tester.pumpAndSettle();
      expect(find.text('2 / 3 data'), findsOneWidget);
      expect(find.text('Belajar Flutter API'), findsNothing);
      expect(find.text('Parsing JSON Dart'), findsOneWidget);
    });

    testWidgets('4. Membuka dan menutup dialog detail post', (
      WidgetTester tester,
    ) async {
      final mockClient = MockClient(
        (_) async => http.Response(jsonEncode(samplePosts), 200),
      );

      await tester.pumpWidget(PostApp(api: PostApi(client: mockClient)));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Belajar Flutter API'));
      await tester.pumpAndSettle();

      expect(find.text('Post #1'), findsOneWidget);
      expect(find.text('User 1'), findsOneWidget);
      expect(find.text('Membahas metode HTTP GET dan JSON'), findsOneWidget);

      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      expect(find.text('Post #1'), findsNothing);
    });

    testWidgets('5. Menampilkan empty state dan tombol Reset Filter', (
      WidgetTester tester,
    ) async {
      final mockClient = MockClient(
        (_) async => http.Response(jsonEncode(samplePosts), 200),
      );

      await tester.pumpWidget(PostApp(api: PostApi(client: mockClient)));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'kata-tidak-ditemukan');
      await tester.pumpAndSettle();

      expect(find.text('0 / 3 data'), findsOneWidget);
      expect(find.text('Tidak ada data yang cocok'), findsOneWidget);

      await tester.tap(find.text('Reset Filter'));
      await tester.pumpAndSettle();
      expect(find.text('3 / 3 data'), findsOneWidget);
    });

    testWidgets('6. Simulasi HTTP 404, Coba Lagi, dan pemulihan endpoint', (
      WidgetTester tester,
    ) async {
      var retryCount = 0;
      final mockClient = MockClient((request) async {
        if (request.url.path == '/posts-invalid') {
          retryCount++;
          return http.Response('Not Found', 404);
        }
        return http.Response(jsonEncode(samplePosts), 200);
      });

      await tester.pumpWidget(PostApp(api: PostApi(client: mockClient)));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Simulasi Error 404'));
      await tester.pumpAndSettle();

      expect(find.text('Gagal mengambil data'), findsOneWidget);
      expect(find.textContaining('Status HTTP 404'), findsOneWidget);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();
      expect(retryCount, 2);

      await tester.tap(find.byTooltip('Kembalikan endpoint normal'));
      await tester.pumpAndSettle();
      expect(find.text('Belajar Flutter API'), findsOneWidget);
    });
  });
}
