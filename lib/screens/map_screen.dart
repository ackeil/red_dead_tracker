import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../app_scope.dart';
import '../models.dart';
import '../widgets/common.dart';
import '../widgets/task_card.dart';
import 'chapter_screen.dart';

/// Tiles do mapa do jogo (os mesmos que o mapa interativo da IGN usa,
/// hospedados pela MapGenie). Existem do zoom 0 ao 7; no 8 o app só amplia.
const _tileUrl = 'https://tiles.mapgenie.io/games/rdr2/world/atlas-v1/{z}/{x}/{y}.jpg';

const _pendingColor = Color(0xFFA4161A);
const _doneColor = Color(0xFF4E8F52);

/// Mapa interativo com os pontos de interesse. Marcar aqui é o mesmo que
/// marcar na lista: os dois usam o mesmo [ProgressStore].
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _controller = MapController();

  /// Capítulo filtrado (null = todos).
  String? _chapterId;
  bool _hideDone = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static String _shortTitle(Chapter c) => c.title.replaceFirst('Capítulo', 'Cap.');

  static LatLng _point(Task t) => LatLng(t.lat!, t.lng!);

  List<Task> _filtered(List<Task> all) => [
        for (final t in all)
          if (_chapterId == null || t.chapter.id == _chapterId) t,
      ];

  void _fit(List<Task> tasks) {
    if (tasks.isEmpty) return;
    _controller.fitCamera(CameraFit.coordinates(
      coordinates: [for (final t in tasks) _point(t)],
      padding: const EdgeInsets.fromLTRB(48, 64, 48, 48),
      maxZoom: 6,
    ));
  }

  void _selectChapter(String? id, List<Task> all) {
    setState(() => _chapterId = id);
    _fit(_filtered(all));
  }

  void _openTask(Task task) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          child: SingleChildScrollView(
            child: TaskCard(
              task: task,
              onOpenInGuide: () {
                Navigator.of(sheetContext).pop();
                openTaskInGuide(context, task);
              },
            ),
          ),
        ),
      ),
    );
  }

  Marker _marker(Task task, bool done) {
    final pin = done
        ? Container(
            decoration: BoxDecoration(
              color: _doneColor,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFF7EEDC), width: 2),
              boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 4)],
            ),
            child: const Icon(Icons.check, size: 16, color: Colors.white),
          )
        : const Icon(
            Icons.location_on,
            size: 40,
            color: _pendingColor,
            shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
          );
    return Marker(
      key: ValueKey(task.id),
      point: _point(task),
      width: done ? 26 : 40,
      height: done ? 26 : 40,
      // O pino aponta para o ponto pela ponta; o "concluído" fica centralizado.
      alignment: done ? Alignment.center : Alignment.topCenter,
      child: GestureDetector(
        onTap: () => _openTask(task),
        child: Tooltip(message: task.name, child: pin),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final store = scope.store;
    final theme = Theme.of(context);

    final all = [for (final t in scope.guide.allTasks) if (t.hasCoords) t];
    final chapters = [
      for (final c in scope.guide.chapters)
        if (c.tasks.any((t) => t.hasCoords)) c,
    ];
    final filtered = _filtered(all);
    final done = store.doneCount(filtered);
    final shown = [
      for (final t in filtered)
        if (!_hideDone || !store.isDone(t.id)) t,
    ];
    // Concluídos primeiro, para os pendentes ficarem por cima.
    shown.sort((a, b) {
      final da = store.isDone(a.id) ? 0 : 1;
      final db = store.isDone(b.id) ? 0 : 1;
      return da.compareTo(db);
    });

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mapa', style: serif),
            Text(
              'Pontos de interesse · $done de ${filtered.length}',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _hideDone ? 'Mostrar concluídos' : 'Ocultar concluídos',
            icon: Icon(_hideDone ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _hideDone = !_hideDone),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              children: [
                ChoiceChip(
                  label: const Text('Todos'),
                  selected: _chapterId == null,
                  onSelected: (_) => _selectChapter(null, all),
                ),
                for (final c in chapters) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(_shortTitle(c)),
                    selected: _chapterId == c.id,
                    onSelected: (_) => _selectChapter(c.id, all),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.small(
        tooltip: 'Enquadrar os pontos',
        onPressed: () => _fit(filtered),
        child: const Icon(Icons.center_focus_strong),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCameraFit: CameraFit.coordinates(
                coordinates: [for (final t in all) _point(t)],
                padding: const EdgeInsets.all(48),
              ),
              minZoom: 2,
              maxZoom: 8,
              backgroundColor: theme.scaffoldBackgroundColor,
              cameraConstraint: CameraConstraint.containCenter(
                bounds: LatLngBounds(LatLng(-60, -170), LatLng(84, 140)),
              ),
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: _tileUrl,
                maxNativeZoom: 7,
                maxZoom: 8,
                userAgentPackageName: 'br.pessoal.rdr2_checklist',
                // Fora da área do mapa o servidor responde 403: vira tile vazio.
                tileProvider: NetworkTileProvider(silenceExceptions: true),
              ),
              MarkerLayer(
                markers: [for (final t in shown) _marker(t, store.isDone(t.id))],
              ),
            ],
          ),
          Positioned(
            left: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Mapa: MapGenie · IGN',
                style: TextStyle(fontSize: 11, color: Colors.white70),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
