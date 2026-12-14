import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_tugas_pert11/main.dart';
import 'package:mobile_tugas_pert11/models/post.dart';

void main() {
  test('Post.fromJson mengonversi num id dan userId menjadi int', () {
    final post = Post.fromJson({
      'id': 101.0,
      'userId': 1,
      'title': 'Model Post',
      'body': 'Parsing tervalidasi tipenya',
    });

    expect(post.id, 101);
    expect(post.userId, 1);
    expect(post.title, 'Model Post');
    expect(post.body, 'Parsing tervalidasi tipenya');
  });

  testWidgets('Tahap 2: menampilkan data dari model Post', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PostApp());

    expect(find.text('Tahap 2: Model Data'), findsOneWidget);
    expect(find.text('Model Post'), findsOneWidget);
    expect(find.text('ID 101: Parsing tervalidasi tipenya'), findsOneWidget);
  });
}
