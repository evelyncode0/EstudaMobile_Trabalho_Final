import 'dart:async';
import 'package:flutter/foundation.dart';
import 'repository.dart';

class TaskViewModel extends ChangeNotifier {
  TaskViewModel(this.repository) {
    reload();
  }
  final TaskRepository repository;
  StreamSubscription<TaskFeed>? _sub;
  TaskFeed? feed;
  String? error;
  bool busy = false;
  bool _disposed = false;
  void reload() {
    _sub?.cancel();
    feed = null;
    error = null;

    _sub = repository.watch().listen(
      (value) {
        if (_disposed) return;
        feed = value;
        error = null;
        notifyListeners();
      },
      onError: (Object error, StackTrace stackTrace) {
        if (_disposed) return;
        error = 'Não foi possível consultar tarefas.';
        notifyListeners();
      },
    );

    notifyListeners();
  }

  Future<void> run(Future<void> Function() action) async {
    if (busy || _disposed) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action().timeout(const Duration(seconds: 10));
    } on TimeoutException {
      error = 'Operação sem confirmação. Verifique a lista antes de repetir.';
    } catch (_) {
      error = 'Operação não concluída. Confira os dados e a conexão.';
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> create(String title) => run(() => repository.create(title));
  Future<void> update(StudyTask task, String title, bool done) =>
      run(() => repository.update(task, title, done));
  Future<void> delete(StudyTask task) => run(() => repository.delete(task));
  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}
