import 'package:material_ui/material_ui.dart';
import 'repository.dart';
import 'view_model.dart';

const Color _primary = Color(0xFF315B85);
const Color _background = Color(0xFFF7F9FC);

class TasksPage extends StatelessWidget {
  const TasksPage({super.key, required this.model});

  final TaskViewModel model;

  Future<void> edit(BuildContext context, [StudyTask? task]) async {
    String value = task?.title ?? '';

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task == null ? 'Nova tarefa' : 'Editar tarefa'),
        content: TextFormField(
          initialValue: value,
          maxLength: 120,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (s) => value = s,
          decoration: const InputDecoration(
            labelText: 'Título da tarefa',
            hintText: 'Ex.: Estudar Flutter',
            prefixIcon: Icon(Icons.edit_note),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _primary,
            ),
            onPressed: () {
              Navigator.pop(context, value.trim());
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (result == null || result.trim().isEmpty) return;

    if (task == null) {
      await model.create(result.trim());
    } else {
      await model.update(task, result.trim(), task.done);
    }
  }

  Future<void> delete(BuildContext context, StudyTask task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir tarefa'),
        content: Text('Deseja realmente excluir "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB42318),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await model.delete(task);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _background,
      child: ListenableBuilder(
        listenable: model,
        builder: (context, _) {
          final feed = model.feed;

          final writable =
              !model.busy && (feed == null || (!feed.cached && !feed.pending));

          final tasks = feed?.tasks ?? [];

          final completed = tasks.where((task) => task.done).length;
          final pending = tasks.length - completed;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // CABEÇALHO
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Minhas tarefas',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF263445),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Organize suas atividades e acompanhe seu progresso.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // RESUMO DAS TAREFAS
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryCard(
                            icon: Icons.pending_actions,
                            label: 'Pendentes',
                            value: '$pending',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SummaryCard(
                            icon: Icons.check_circle_outline,
                            label: 'Concluídas',
                            value: '$completed',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // BOTÃO NOVA TAREFA
                    SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: writable ? () => edit(context) : null,
                        icon: const Icon(Icons.add),
                        label: const Text(
                          'Nova tarefa',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: _primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (model.busy)
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: _primary,
                ),

              // IDENTIFICAÇÃO DA ORIGEM DOS DADOS
              if (feed != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 4,
                  ),
                  child: _ConnectionStatus(
                    text: feed.pending
                        ? 'Alterações aguardando sincronização'
                        : feed.cached
                            ? 'Dados em cache — somente leitura'
                            : 'Conectado ao Firestore',
                    offline: feed.cached || feed.pending,
                  ),
                ),

              // ERRO
              if (model.error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Color(0xFFB42318),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            model.error!,
                            style: const TextStyle(
                              color: Color(0xFFB42318),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Tentar novamente',
                          onPressed: model.busy ? null : model.reload,
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                  ),
                ),

              // CONTEÚDO
              Expanded(
                child: feed == null
                    ? _LoadingOrError(
                        busy: model.busy,
                        hasError: model.error != null,
                        onReload: model.reload,
                      )
                    : tasks.isEmpty
                        ? const _EmptyTasks()
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              20,
                              12,
                              20,
                              24,
                            ),
                            itemCount: tasks.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final task = tasks[index];

                              return _TaskCard(
                                task: task,
                                writable: writable,
                                onChanged: (value) {
                                  model.update(
                                    task,
                                    task.title,
                                    value ?? false,
                                  );
                                },
                                onEdit: () => edit(context, task),
                                onDelete: () => delete(context, task),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// CARTÃO DE RESUMO

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE8ECF1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: _primary, size: 25),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF263445),
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// CARTÃO DE TAREFA

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.writable,
    required this.onChanged,
    required this.onEdit,
    required this.onDelete,
  });

  final StudyTask task;
  final bool writable;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE8ECF1)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 5,
        ),
        child: Row(
          children: [
            Checkbox(
              value: task.done,
              activeColor: _primary,
              onChanged: writable ? onChanged : null,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color:
                          task.done ? Colors.black45 : const Color(0xFF263445),
                      decoration: task.done
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    task.done ? 'Concluída' : 'Pendente',
                    style: TextStyle(
                      fontSize: 11,
                      color: task.done
                          ? Colors.green
                          : const Color.fromARGB(228, 247, 6, 6),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Editar tarefa',
              onPressed: writable ? onEdit : null,
              icon: const Icon(
                Icons.edit_outlined,
                size: 20,
                color: _primary,
              ),
            ),
            IconButton(
              tooltip: 'Excluir tarefa',
              onPressed: writable ? onDelete : null,
              icon: const Icon(
                Icons.delete_outline,
                size: 21,
                color: Color(0xFFB42318),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// STATUS DA CONEXÃO

class _ConnectionStatus extends StatelessWidget {
  const _ConnectionStatus({
    required this.text,
    required this.offline,
  });

  final String text;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          offline ? Icons.cloud_off_outlined : Icons.cloud_done_outlined,
          size: 16,
          color: offline ? Colors.orange.shade800 : Colors.green.shade700,
        ),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }
}

// ESTADO VAZIO

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 76,
              width: 76,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0F7),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.checklist_rounded,
                color: _primary,
                size: 38,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Nenhuma tarefa por aqui',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Color(0xFF263445),
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Adicione sua primeira tarefa e comece a organizar seus estudos.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// CARREGAMENTO E ERRO

class _LoadingOrError extends StatelessWidget {
  const _LoadingOrError({
    required this.busy,
    required this.hasError,
    required this.onReload,
  });

  final bool busy;
  final bool hasError;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    if (hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 42,
              color: Colors.black38,
            ),
            const SizedBox(height: 12),
            const Text('Não foi possível carregar as tarefas.'),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onReload,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    return Center(
      child: busy
          ? const CircularProgressIndicator(color: _primary)
          : const Text('Carregando tarefas...'),
    );
  }
}
