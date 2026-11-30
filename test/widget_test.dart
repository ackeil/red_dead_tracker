import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rdr2_checklist/animals.dart';
import 'package:rdr2_checklist/models.dart';

void main() {
  test('o roteiro carrega todas as tarefas com IDs únicos', () {
    final json = jsonDecode(File('assets/data/schedule.json').readAsStringSync())
        as Map<String, dynamic>;
    final guide = Guide.fromJson(json);
    expect(guide.chapters.length, 7);
    // 489 tarefas do roteiro + 48 pontos de interesse
    expect(guide.allTasks.length, 537);
    expect(guide.orderedIds.toSet().length, 537);
    // (o "Trading post" do roteiro também é um Point of Interest, por isso
    // contamos só as abas de pontos de interesse)
    expect(guide.allTasks.where((t) => t.id.contains('-poi-')).length, 48);
    expect(guide.allTasks.first.chapter.title, 'Capítulo 1');
  });

  test('guia de animais cobre os capítulos do roteiro', () {
    final guide = Guide.fromJson(
        jsonDecode(File('assets/data/schedule.json').readAsStringSync()) as Map<String, dynamic>);
    final animals = AnimalGuide.fromJson(
        jsonDecode(File('assets/data/animals.json').readAsStringSync()) as Map<String, dynamic>);
    final chapterIds = guide.chapters.map((c) => c.id).toSet();
    expect(animals.areas.keys.toSet(), chapterIds);
    expect(animals.species.length, 55);
    for (final s in animals.species) {
      expect(s.url, startsWith('https://www.ign.com/wikis/red-dead-redemption-2/'));
      expect(chapterIds.containsAll(s.chapters), isTrue, reason: s.title);
    }
    expect(animals.forChapter('ch5'), isEmpty); // Guarma
    expect(animals.forChapter('ch2').where((s) => s.legendary), isNotEmpty);
  });

  test('links de vídeo do YouTube', () {
    const v = Video(id: 'OY1kvZUyc0s', start: 558);
    expect(v.uri.toString(), 'https://www.youtube.com/watch?v=OY1kvZUyc0s&t=558s');
    expect(v.startLabel, '9:18');
  });
}
