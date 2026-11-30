import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Uma espécie (ou grupo de variantes) do guia de animais da IGN.
class Species {
  Species({
    required this.id,
    required this.title,
    required this.animals,
    required this.url,
    required this.where,
    required this.regions,
    required this.legendary,
    required this.chapters,
  });

  factory Species.fromJson(Map<String, dynamic> j) => Species(
        id: j['id'] as String,
        title: j['title'] as String,
        animals: (j['animals'] as List).cast<String>(),
        url: j['url'] as String,
        where: j['where'] as String,
        regions: (j['regions'] as List).cast<String>(),
        legendary: j['legendary'] as bool? ?? false,
        chapters: (j['chapters'] as List).cast<String>(),
      );

  final String id;
  final String title;

  /// Nomes exatos da lista de animais da IGN cobertos por esta página.
  final List<String> animals;

  /// Página da espécie no guia da IGN.
  final String url;

  /// Resumo (em português) de onde a IGN diz que o animal aparece.
  final String where;
  final List<String> regions;
  final bool legendary;

  /// IDs dos capítulos em que o animal fica perto do acampamento.
  final List<String> chapters;
}

class ChapterArea {
  const ChapterArea({required this.camp, required this.regions});

  final String camp;
  final List<String> regions;
}

class AnimalGuide {
  AnimalGuide({
    required this.source,
    required this.areas,
    required this.species,
    required this.unlisted,
  });

  factory AnimalGuide.fromJson(Map<String, dynamic> j) => AnimalGuide(
        source: j['source'] as String,
        areas: {
          for (final e in (j['chapters'] as Map<String, dynamic>).entries)
            e.key: ChapterArea(
              camp: (e.value as Map<String, dynamic>)['camp'] as String,
              regions: ((e.value as Map<String, dynamic>)['regions'] as List).cast<String>(),
            ),
        },
        species: (j['species'] as List)
            .cast<Map<String, dynamic>>()
            .map(Species.fromJson)
            .toList(),
        unlisted: (j['unlisted'] as List).cast<String>(),
      );

  static Future<AnimalGuide> load() async {
    final raw = await rootBundle.loadString('assets/data/animals.json');
    return AnimalGuide.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Página "Animals" da IGN (lista completa).
  final String source;
  final Map<String, ChapterArea> areas;
  final List<Species> species;

  /// Animais da lista da IGN sem página de localização no guia.
  final List<String> unlisted;

  List<Species> forChapter(String chapterId) =>
      species.where((s) => s.chapters.contains(chapterId)).toList();
}
