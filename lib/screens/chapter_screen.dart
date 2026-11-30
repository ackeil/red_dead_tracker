import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models.dart';
import '../widgets/app_menu.dart';
import '../widgets/common.dart';
import '../widgets/task_card.dart';
import 'animals_screen.dart';

/// Abre o capítulo da tarefa, na parte certa, rolando até ela.
void openTaskInGuide(BuildContext context, Task task) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => ChapterScreen(
      chapter: task.chapter,
      initialSection: task.chapter.sections.indexOf(task.section),
      focusTaskId: task.id,
    ),
  ));
}

class ChapterScreen extends StatelessWidget {
  const ChapterScreen({
    super.key,
    required this.chapter,
    this.initialSection = 0,
    this.focusTaskId,
  });

  final Chapter chapter;
  final int initialSection;
  final String? focusTaskId;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).store;
    final tasks = store.visible(chapter.tasks).toList();
    final done = store.doneCount(tasks);
    final theme = Theme.of(context);

    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(chapter.title, style: serif),
        Text(
          '$done de ${tasks.length} · ${percent(done, tasks.length)}',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );

    final actions = [
      IconButton(
        tooltip: 'Animais da região',
        icon: const Icon(Icons.pets),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => AnimalsScreen(chapter: chapter)),
        ),
      ),
      const AppMenu(),
    ];

    if (chapter.sections.length == 1) {
      return Scaffold(
        appBar: AppBar(title: title, actions: actions),
        body: SectionView(section: chapter.sections.first, focusTaskId: focusTaskId),
      );
    }

    return DefaultTabController(
      length: chapter.sections.length,
      initialIndex: initialSection.clamp(0, chapter.sections.length - 1),
      child: Scaffold(
        appBar: AppBar(
          title: title,
          actions: actions,
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final s in chapter.sections) _SectionTab(section: s),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final s in chapter.sections)
              SectionView(section: s, focusTaskId: focusTaskId),
          ],
        ),
      ),
    );
  }
}

class _SectionTab extends StatelessWidget {
  const _SectionTab({required this.section});

  final Section section;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).store;
    final tasks = store.visible(section.tasks).toList();
    final complete = tasks.isNotEmpty && store.doneCount(tasks) == tasks.length;
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(section.title),
          if (complete) ...[
            const SizedBox(width: 6),
            Icon(Icons.check_circle, size: 16, color: Colors.green.shade400),
          ],
        ],
      ),
    );
  }
}

/// Lista de tarefas de uma parte ("Part I", "Part II"...).
class SectionView extends StatefulWidget {
  const SectionView({super.key, required this.section, this.focusTaskId});

  final Section section;
  final String? focusTaskId;

  @override
  State<SectionView> createState() => _SectionViewState();
}

class _SectionViewState extends State<SectionView> {
  final _focusKey = GlobalKey();

  bool get _hasFocus =>
      widget.focusTaskId != null && widget.section.tasks.any((t) => t.id == widget.focusTaskId);

  @override
  void initState() {
    super.initState();
    if (_hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _focusKey.currentContext;
        if (ctx != null && ctx.mounted) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.15,
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
          );
        }
      });
    }
  }

  Future<void> _markAll(bool value, List<Task> tasks) async {
    final store = AppScope.read(context).store;
    final ok = await confirm(
      context,
      title: value ? 'Marcar a parte inteira?' : 'Desmarcar a parte inteira?',
      message: value
          ? 'Todas as ${tasks.length} tarefas de “${widget.section.title}” serão marcadas como feitas.'
          : 'Todas as ${tasks.length} tarefas de “${widget.section.title}” voltarão a ficar pendentes.',
      action: value ? 'Marcar' : 'Desmarcar',
    );
    if (ok) store.setMany(tasks.map((t) => t.id), value);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).store;
    final theme = Theme.of(context);
    final tasks = store.visible(widget.section.tasks).toList();
    final done = store.doneCount(tasks);
    final allDone = tasks.isNotEmpty && done == tasks.length;
    final shown = tasks
        .where((t) => !(store.hideDone && store.isDone(t.id)) || t.id == widget.focusTaskId)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${widget.section.title} · $done de ${tasks.length} feitas',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                TextButton(
                  onPressed: tasks.isEmpty ? null : () => _markAll(!allDone, tasks),
                  child: Text(allDone ? 'Desmarcar tudo' : 'Marcar tudo'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 14),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio(done, tasks.length),
                minHeight: 6,
                color: allDone ? Colors.green.shade400 : null,
              ),
            ),
          ),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Column(
                children: [
                  Icon(Icons.verified, size: 48, color: Colors.green.shade400),
                  const SizedBox(height: 12),
                  Text('Tudo feito nesta parte!', style: theme.textTheme.titleMedium),
                ],
              ),
            ),
          for (final t in shown) ...[
            TaskCard(
              key: t.id == widget.focusTaskId ? _focusKey : ValueKey(t.id),
              task: t,
              highlighted: t.id == widget.focusTaskId,
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
