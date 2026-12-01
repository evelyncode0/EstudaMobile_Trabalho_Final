import 'service.dart';

class StudyTask {
  const StudyTask(this.id, this.title, this.done);
  final String id, title;
  final bool done;
}

class TaskFeed {
  const TaskFeed(this.tasks, this.cached, this.pending);
  final List<StudyTask> tasks;
  final bool cached, pending;
}

class TaskRepository {
  TaskRepository(this.service);
  final TaskService service;
  Stream<TaskFeed> watch() => service.watch().map((snapshot) => TaskFeed(
      snapshot.docs
          .map((doc) =>
              StudyTask(doc.id, doc['title'] as String, doc['done'] as bool))
          .toList(),
      snapshot.metadata.isFromCache,
      snapshot.metadata.hasPendingWrites));
  String validate(String title) {
    final value = title.trim();
    if (value.isEmpty || value.length > 120) {
      throw ArgumentError('Título deve ter de 1 a 120 caracteres');
    }
    return value;
  }

  Future<void> create(String title) => service.create(validate(title));
  Future<void> update(StudyTask task, String title, bool done) =>
      service.update(task.id, validate(title), done);
  Future<void> delete(StudyTask task) => service.delete(task.id);
}
