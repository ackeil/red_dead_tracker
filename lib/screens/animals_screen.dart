import 'package:flutter/material.dart';

import '../animals.dart';
import '../app_scope.dart';
import '../models.dart';
import '../widgets/common.dart';

/// Referência: animais que ficam perto do acampamento do capítulo,
/// com link para a página de cada um no guia da IGN.
class AnimalsScreen extends StatelessWidget {
  const AnimalsScreen({super.key, required this.chapter});

  final Chapter chapter;

  @override
  Widget build(BuildContext context) {
    final animals = AppScope.of(context).animals;
    final theme = Theme.of(context);
    final area = animals.areas[chapter.id];
    final list = animals.forChapter(chapter.id)
      ..sort((a, b) => a.title.compareTo(b.title));
    final legendary = list.where((s) => s.legendary).toList();
    final common = list.where((s) => !s.legendary).toList();

    Widget header(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
          child: Text(text, style: theme.textTheme.titleMedium?.merge(serif)),
        );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Animais da região', style: serif),
            Text(
              chapter.title,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
        children: [
          if (area != null) _AreaCard(area: area),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 8),
              child: Text(
                area == null || area.regions.isEmpty
                    ? 'O guia da IGN não indica a localização de nenhum animal desta região.'
                    : 'Nenhum animal do guia da IGN tem localização nessas regiões.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          if (legendary.isNotEmpty) ...[
            header('Lendários (${legendary.length})'),
            for (final s in legendary) _SpeciesCard(species: s),
          ],
          if (common.isNotEmpty) ...[
            header('Animais (${common.length})'),
            for (final s in common) _SpeciesCard(species: s),
          ],
          const SizedBox(height: 16),
          _UnlistedCard(animals: animals),
        ],
      ),
    );
  }
}

class _AreaCard extends StatelessWidget {
  const _AreaCard({required this.area});

  final ChapterArea area;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.home_outlined, size: 18, color: muted),
                const SizedBox(width: 6),
                Expanded(child: Text('Acampamento: ${area.camp}', style: theme.textTheme.bodyMedium)),
              ],
            ),
            if (area.regions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final r in area.regions)
                    Tag(label: r, color: theme.colorScheme.primary, icon: Icons.place_outlined),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SpeciesCard extends StatelessWidget {
  const _SpeciesCard({required this.species});

  final Species species;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final accent = species.legendary ? const Color(0xFFF2C96B) : const Color(0xFFC29A5E);
    final variants = species.animals.length > 1 || species.animals.first != species.title;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        margin: EdgeInsets.zero,
        color: theme.colorScheme.surfaceContainerHigh,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: accent.withAlpha(70)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(species.legendary ? Icons.star : Icons.pets, size: 20, color: accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      species.title,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              if (variants) ...[
                const SizedBox(height: 4),
                Text(
                  species.animals.join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
              const SizedBox(height: 8),
              Text(species.where, style: theme.textTheme.bodyMedium?.copyWith(height: 1.35)),
              const SizedBox(height: 6),
              Text(
                'Regiões: ${species.regions.join(', ')}',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              const SizedBox(height: 10),
              FilledButton.tonalIcon(
                onPressed: () => openUrl(context, Uri.parse(species.url)),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Guia IGN'),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnlistedCard extends StatelessWidget {
  const _UnlistedCard({required this.animals});

  final AnimalGuide animals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ExpansionTile(
        leading: const Icon(Icons.info_outline),
        title: Text('Sem localização no guia (${animals.unlisted.length})'),
        subtitle: const Text('Animais da lista da IGN sem página com a região'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            animals.unlisted.join(' · '),
            style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => openUrl(context, Uri.parse(animals.source)),
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('Ver lista completa na IGN'),
          ),
        ],
      ),
    );
  }
}
