import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../widgets/task_card.dart';
import 'chapter_screen.dart';

/// Busca por missão, local, desafio ou texto das observações.
class TaskSearchDelegate extends SearchDelegate<void> {
  TaskSearchDelegate() : super(searchFieldLabel: 'Missão, local, desafio…');

  @override
  List<Widget> buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            tooltip: 'Limpar',
            icon: const Icon(Icons.clear),
            onPressed: () => query = '',
          ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        tooltip: 'Voltar',
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _results(context);

  @override
  Widget buildSuggestions(BuildContext context) => _results(context);

  Widget _results(BuildContext context) {
    final scope = AppScope.of(context);
    final q = query.trim().toLowerCase();
    if (q.length < 2) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Digite pelo menos 2 letras.\nEx.: “Legendary”, “Saint Denis”, “Gambler 8”.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final matches = scope.guide.allTasks
        .where((t) => scope.store.isCountable(t) && t.matches(q))
        .toList();
    if (matches.isEmpty) {
      return const Center(child: Text('Nada encontrado.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: matches.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Text('${matches.length} resultado(s)',
              style: Theme.of(context).textTheme.labelLarge);
        }
        final t = matches[i - 1];
        return TaskCard(
          key: ValueKey(t.id),
          task: t,
          onOpenInGuide: () => openTaskInGuide(context, t),
        );
      },
    );
  }
}
