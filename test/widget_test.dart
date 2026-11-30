import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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
    expect(guide.allTasks.where((t) => t.activity == 'Point of Interest').length, 48);
    expect(guide.allTasks.first.chapter.title, 'Capítulo 1');
  });

  test('links de vídeo do YouTube', () {
    const v = Video(id: 'OY1kvZUyc0s', start: 558);
    expect(v.uri.toString(), 'https://www.youtube.com/watch?v=OY1kvZUyc0s&t=558s');
    expect(v.startLabel, '9:18');
  });
}
