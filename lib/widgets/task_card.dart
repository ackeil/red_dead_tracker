import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models.dart';
import 'common.dart';

class TaskCard extends StatefulWidget {
  const TaskCard({
    super.key,
    required this.task,
    this.highlighted = false,
    this.onOpenInGuide,
  });

  final Task task;
  final bool highlighted;

  /// Se informado, mostra capítulo/parte e um botão "Ver no roteiro"
  /// (usado na busca).
  final VoidCallback? onOpenInGuide;

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _expanded = false;

  void _toggle() {
    final store = AppScope.read(context).store;
    final messenger = ScaffoldMessenger.of(context);
    final task = widget.task;
    final nowDone = !store.isDone(task.id);
    store.setDone(task.id, nowDone);
    if (nowDone && store.hideDone) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text('Concluída: ${task.name}'),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () => store.setDone(task.id, false),
          ),
        ));
    }
  }

  String _videoLabel(Video v, int index, int count) {
    if (v.isLink) return v.label ?? 'Abrir guia';
    if (v.isSearch) return 'Buscar vídeo';
    if (v.isPlaylist) return 'Playlist';
    final base = count > 1 ? 'Vídeo ${index + 1}' : 'Vídeo';
    final start = v.startLabel;
    return start == null ? base : '$base ($start)';
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final store = AppScope.of(context).store;
    final done = store.isDone(task.id);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cat = categoryStyle(task.activity);
    final muted = scheme.onSurfaceVariant;

    return Card(
      margin: EdgeInsets.zero,
      color: done ? scheme.surfaceContainerLow : scheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: widget.highlighted
            ? BorderSide(color: scheme.primary, width: 2)
            : BorderSide(color: cat.color.withAlpha(done ? 20 : 60)),
      ),
      child: InkWell(
        onTap: _toggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 6, 14, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Transform.scale(
                scale: 1.2,
                child: Checkbox(value: done, onChanged: (_) => _toggle()),
              ),
              Expanded(
                child: Opacity(
                  opacity: done ? 0.55 : 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Tag(label: task.activity, color: cat.color, icon: cat.icon),
                          if (task.optional)
                            const Tag(label: 'Não conta p/ 100%', color: Color(0xFF8D8478)),
                          if (task.icon.isNotEmpty)
                            Tag(
                              label: 'Mapa: ${task.icon}',
                              color: muted,
                              icon: Icons.map_outlined,
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        task.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (task.location.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.place_outlined, size: 16, color: muted),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                task.location,
                                style: theme.textTheme.bodySmall?.copyWith(color: muted),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (widget.onOpenInGuide != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${task.chapter.title} · ${task.section.title}',
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.primary),
                        ),
                      ],
                      if (task.notes.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => setState(() => _expanded = !_expanded),
                          child: AnimatedSize(
                            duration: const Duration(milliseconds: 180),
                            alignment: Alignment.topCenter,
                            child: Text(
                              task.notes,
                              maxLines: _expanded ? null : 3,
                              overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
                            ),
                          ),
                        ),
                      ],
                      if (task.videos.isNotEmpty || widget.onOpenInGuide != null) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (var i = 0; i < task.videos.length; i++)
                              FilledButton.tonalIcon(
                                onPressed: () => openVideo(context, task.videos[i]),
                                icon: Icon(
                                  task.videos[i].isLink
                                      ? Icons.open_in_new
                                      : task.videos[i].isSearch
                                      ? Icons.youtube_searched_for
                                      : task.videos[i].isPlaylist
                                          ? Icons.playlist_play
                                          : Icons.play_circle_outline,
                                  size: 18,
                                ),
                                label: Text(_videoLabel(task.videos[i], i, task.videos.length)),
                                style: FilledButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                ),
                              ),
                            if (widget.onOpenInGuide != null)
                              OutlinedButton.icon(
                                onPressed: widget.onOpenInGuide,
                                icon: const Icon(Icons.format_list_numbered, size: 18),
                                label: const Text('Ver no roteiro'),
                                style: OutlinedButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
