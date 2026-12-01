import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:estuda_mobile/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('cadastro, CRUD e logout em emuladores', (tester) async {
    if (!const bool.fromEnvironment('USE_EMULATORS')) {
      throw StateError('Use somente emuladores');
    }

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 200; i++) {
        await tester.pump(const Duration(milliseconds: 100));

        if (finder.evaluate().isNotEmpty) {
          return;
        }
      }

      fail('Não encontrado: $finder');
    }

    Future<void> waitUntilGone(Finder finder) async {
      for (var i = 0; i < 200; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (finder.evaluate().isEmpty) return;
      }
      fail('Ainda está visível: $finder');
    }

    Future<void> waitForEnabledIconButton(Finder finder) async {
      final buttonFinder =
          find.ancestor(of: finder, matching: find.byType(IconButton));
      for (var i = 0; i < 200; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        final buttons = buttonFinder
            .evaluate()
            .map((element) => element.widget)
            .whereType<IconButton>();
        if (buttons.any((button) => button.onPressed != null)) return;
      }
      fail('Botão não habilitou: $finder');
    }

    // Inicializa o aplicativo e garante que não há sessão anterior
    await app.main();
    await tester.pumpAndSettle();

    await FirebaseAuth.instance.signOut();
    await tester.pumpAndSettle();

    final email = 'teste${DateTime.now().millisecondsSinceEpoch}@example.com';

    // Cadastro
    await tester.tap(find.text('Cadastrar-se'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), email);
    await tester.enterText(fields.at(1), 'Teste12345!');
    await tester.enterText(fields.at(2), 'Teste12345!');

    await tester.tap(find.text('Criar conta'));

    await waitFor(find.text('Minhas tarefas'));
    await waitUntilGone(find.text('Crie sua conta'));
    await tester.pumpAndSettle();
    // CREATE: cria uma tarefa
    await tester.tap(find.text('Nova tarefa'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField),
      'Revisar Flutter',
    );

    await tester.tap(find.text('Salvar'));
    await waitFor(find.text('Revisar Flutter'));
    await waitFor(find.text('Conectado ao Firestore'));

    // UPDATE: edita a tarefa
    final editButton = find.byTooltip('Editar tarefa');
    await waitForEnabledIconButton(editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();
    await waitFor(find.byType(TextFormField));

    await tester.enterText(
      find.byType(TextFormField),
      'Revisar Dart',
    );

    await tester.tap(find.text('Salvar'));
    await waitFor(find.text('Revisar Dart'));
    await waitFor(find.text('Conectado ao Firestore'));

    // DELETE: exclui a tarefa
    final deleteButton = find.byTooltip('Excluir tarefa');
    await waitForEnabledIconButton(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    await waitFor(find.textContaining('Deseja realmente excluir'));
    await tester.tap(find.text('Excluir'));
    await waitFor(find.text('Nenhuma tarefa por aqui'));

    // LOGOUT: encerra a sessão
    await tester.tap(find.byTooltip('Sair'));
    await waitFor(find.text('Entrar'));
  });
}
