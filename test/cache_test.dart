import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:estuda_mobile/books/service.dart';
import 'package:estuda_mobile/books/repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('converte JSON e recupera cache na falha HTTP', () async {
    SharedPreferences.setMockInitialValues({});
    var offline = false;
    final client = MockClient((_) async => offline
        ? http.Response('', 503)
        : http.Response('{"docs":[{"title":"Flutter"}]}', 200));
    final repository = BookRepository(
        BookService(client), await SharedPreferences.getInstance());
    expect((await repository.search('flutter')).cached, false);
    offline = true;
    final result = await repository.search('flutter');
    expect(result.cached, true);
    expect(result.books.map((book) => book.title).toList(), ['Flutter']);
    await expectLater(repository.search('outra'), throwsStateError);
    client.close();
  });
}
