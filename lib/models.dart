import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Um link da tarefa: vídeo do YouTube (opcionalmente com tempo inicial),
/// playlist, busca no YouTube (pontos de interesse, pedidos) ou um link
/// comum para um guia ([url] + [label]).
class Video {
  const Video({this.id, this.start, this.list, this.search, this.url, this.label});

  factory Video.fromJson(Map<String, dynamic> j) => Video(
        id: j['id'] as String?,
        start: j['t'] as int?,
        list: j['list'] as String?,
        search: j['search'] as String?,
        url: j['url'] as String?,
        label: j['label'] as String?,
      );

  final String? id;
  final int? start;
  final String? list;
  final String? search;
  final String? url;
  final String? label;

  bool get isLink => url != null;
  bool get isSearch => search != null;
  bool get isPlaylist => id == null && list != null;

  Uri get uri {
    final link = url;
    if (link != null) return Uri.parse(link);
    final vid = id;
    if (vid != null) {
      return Uri.https('www.youtube.com', '/watch', {
        'v': vid,
        if (start != null) 't': '${start}s',
      });
    }
    final q = search;
    if (q != null) {
      return Uri.https('www.youtube.com', '/results', {'search_query': q});
    }
    return Uri.https('www.youtube.com', '/playlist', {'list': list ?? ''});
  }

  /// "9:18" para vídeos que começam num ponto específico.
  String? get startLabel {
    final s = start;
    if (s == null) return null;
    final sec = (s % 60).toString().padLeft(2, '0');
    return '${s ~/ 60}:$sec';
  }
}

class Task {
  Task({
    required this.id,
    required this.activity,
    required this.name,
    required this.location,
    required this.icon,
    required this.notes,
    required this.optional,
    required this.videos,
    this.lat,
    this.lng,
  });

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] as String,
        activity: j['activity'] as String,
        name: j['name'] as String,
        location: j['location'] as String,
        icon: j['icon'] as String,
        notes: j['notes'] as String,
        optional: j['optional'] as bool? ?? false,
        videos: ((j['videos'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()
            .map(Video.fromJson)
            .toList(),
        lat: (j['lat'] as num?)?.toDouble(),
        lng: (j['lng'] as num?)?.toDouble(),
      );

  final String id;

  /// Coluna "Activity" do guia (ex.: "Story", "Gambler 4").
  final String activity;

  /// Coluna "Name/Details".
  final String name;
  final String location;

  /// Coluna "Map Icon" (letra/símbolo que aparece no mapa do jogo).
  final String icon;
  final String notes;

  /// Itens marcados como "Non 100%" no guia (úteis, mas não contam para o 100%).
  final bool optional;
  final List<Video> videos;

  /// Posição no mapa interativo (mesmo sistema de coordenadas dos tiles da
  /// MapGenie, usados pela IGN). Só os pontos de interesse têm.
  final double? lat;
  final double? lng;
  bool get hasCoords => lat != null && lng != null;

  late final Section section;
  Chapter get chapter => section.chapter;

  bool matches(String query) =>
      '$activity $name $location $notes'.toLowerCase().contains(query);
}

class Section {
  Section({required this.id, required this.title, required this.tasks});

  final String id;
  final String title;
  final List<Task> tasks;
  late final Chapter chapter;
}

class Chapter {
  Chapter({required this.id, required this.title, required this.sections});

  final String id;
  final String title;
  final List<Section> sections;

  Iterable<Task> get tasks => sections.expand((s) => s.tasks);
}

class Guide {
  Guide({required this.source, required this.author, required this.chapters})
      : allTasks = chapters.expand((c) => c.tasks).toList(growable: false);

  factory Guide.fromJson(Map<String, dynamic> j) {
    final chapters = <Chapter>[];
    for (final cj in (j['chapters'] as List).cast<Map<String, dynamic>>()) {
      final sections = <Section>[];
      for (final sj in (cj['sections'] as List).cast<Map<String, dynamic>>()) {
        final tasks = (sj['tasks'] as List)
            .cast<Map<String, dynamic>>()
            .map(Task.fromJson)
            .toList();
        sections.add(Section(
          id: sj['id'] as String,
          title: sj['title'] as String,
          tasks: tasks,
        ));
      }
      final chapter = Chapter(
        id: cj['id'] as String,
        title: cj['title'] as String,
        sections: sections,
      );
      for (final s in sections) {
        s.chapter = chapter;
        for (final t in s.tasks) {
          t.section = s;
        }
      }
      chapters.add(chapter);
    }
    return Guide(
      source: j['source'] as String,
      author: j['author'] as String,
      chapters: chapters,
    );
  }

  static Future<Guide> load() async {
    final raw = await rootBundle.loadString('assets/data/schedule.json');
    return Guide.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  final String source;
  final String author;
  final List<Chapter> chapters;

  /// Todas as tarefas na ordem do roteiro.
  final List<Task> allTasks;

  List<String> get orderedIds => [for (final t in allTasks) t.id];
}
