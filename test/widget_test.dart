import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_tugas_pert11/main.dart';

void main() {
  testWidgets('Tahap 0: menampilkan judul AppBar dan teks kerangka awal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PostApp());

    expect(find.text('Praktikum 11: REST API'), findsOneWidget);
    expect(find.text('Belum ada data dari server'), findsOneWidget);
  });
}
