import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models.dart';
import '../widgets/app_menu.dart';
import '../widgets/common.dart';
import 'chapter_screen.dart';
import 'search.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _continue(BuildContext context) {
    final scope = AppScope.read(context);
    final store = scope.store;
    for (final t in scope.guide.allTasks) {
      if (store.isCountable(t) && !store.isDone(t.id)) {
        openTaskInGuide(context, t);
        return;
      }
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tudo concluído. Best in the West! 🤠')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final guide = scope.guide;
    final store = scope.store;
    final all = store.visible(guide.allTasks).toList();
    final done = store.doneCount(all);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('RDR2 · 100%', style: serif),
        actions: [
          IconButton(
            tooltip: 'Buscar',
            icon: const Icon(Icons.search),
            onPressed: () => showSearch(context: context, delegate: TaskSearchDelegate()),
          ),
          const AppMenu(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          _OverallCard(done: done, total: all.length, onContinue: () => _continue(context)),
          const SizedBox(height: 20),
          Text('Roteiro', style: theme.textTheme.titleLarge?.merge(serif)),
          const SizedBox(height: 8),
          for (final ch in guide.chapters) ...[
            _ChapterCard(chapter: ch),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          Text(
            'Guia: ${guide.author}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _OverallCard extends StatelessWidget {
  const _OverallCard({required this.done, required this.total, required this.onContinue});

  final int done;
  final int total;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7A1418), Color(0xFF3A2116)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progresso total',
            style: theme.textTheme.labelLarge?.copyWith(color: const Color(0xFFF2E6D0)),
          ),
          const SizedBox(height: 4),
          Text(
            percent(done, total),
            style: serif.copyWith(fontSize: 52, color: const Color(0xFFF7EEDC), height: 1.1),
          ),
          Text(
            '$done de $total tarefas',
            style: theme.textTheme.bodyMedium?.copyWith(color: const Color(0xFFE6D6BC)),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio(done, total),
              minHeight: 10,
              backgroundColor: Colors.black26,
              color: const Color(0xFFF2C96B),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onContinue,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Continuar de onde parei'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF7EEDC),
              foregroundColor: const Color(0xFF5A1012),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard({required this.chapter});

  final Chapter chapter;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).store;
    final tasks = store.visible(chapter.tasks).toList();
    final done = store.doneCount(tasks);
    final parts = chapter.sections.length;
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => ChapterScreen(chapter: chapter)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ProgressRing(done: done, total: tasks.length),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(chapter.title, style: theme.textTheme.titleMedium?.merge(serif)),
                    const SizedBox(height: 2),
                    Text(
                      '$done de ${tasks.length} · ${parts == 1 ? '1 parte' : '$parts partes'}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
