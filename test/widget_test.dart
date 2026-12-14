import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_tugas_pert11/main.dart';

void main() {
  testWidgets('Tahap 1: mengurai JSON lokal dan menampilkan title serta body', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PostApp());

    expect(find.text('Tahap 1: JSON Lokal'), findsOneWidget);
    expect(find.text('Belajar JSON'), findsOneWidget);
    expect(find.text('Data lokal'), findsOneWidget);
  });
}
