import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rdr2_checklist/animals.dart';
import 'package:rdr2_checklist/backup.dart';
import 'package:rdr2_checklist/models.dart';

Guide loadGuide() => Guide.fromJson(
    jsonDecode(File('assets/data/schedule.json').readAsStringSync()) as Map<String, dynamic>);

/// Gera um código no formato antigo (1 bit por tarefa) para a ordem dada.
String legacyCode(List<String> order, Set<String> done) {
  final bytes = List<int>.filled((order.length + 7) ~/ 8, 0);
  for (var i = 0; i < order.length; i++) {
    if (done.contains(order[i])) bytes[i >> 3] |= 1 << (i & 7);
  }
  return 'RDR2-${order.length}-${base64Url.encode(bytes)}';
}

/// Pontos de interesse que entraram junto com o mapa.
const _newMapPois = {
  'ch6-poi-13',
  'ep-poi-16', 'ep-poi-17', 'ep-poi-18', 'ep-poi-19',
  'ep-poi-20', 'ep-poi-21', 'ep-poi-22', 'ep-poi-23',
};

void main() {
  test('o roteiro carrega todas as tarefas com IDs únicos', () {
    final json = jsonDecode(File('assets/data/schedule.json').readAsStringSync())
        as Map<String, dynamic>;
    final guide = Guide.fromJson(json);
    expect(guide.chapters.length, 7);
    // 489 tarefas do roteiro + 57 pontos de interesse + 22 pedidos do acampamento
    expect(guide.allTasks.length, 568);
    expect(guide.orderedIds.toSet().length, 568);
    expect(guide.allTasks.where((t) => t.id.contains('-req-')).length, 22);
    expect(guide.allTasks.where((t) => t.activity == 'Item Request').length, 22);
    // (o "Trading post" do roteiro também é um Point of Interest, por isso
    // contamos só as abas de pontos de interesse)
    expect(guide.allTasks.where((t) => t.id.contains('-poi-')).length, 57);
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

  test('pontos do mapa têm coordenadas', () {
    final guide = loadGuide();
    final onMap = guide.allTasks.where((t) => t.hasCoords).toList();
    // 56 pontos das abas (todos menos o Hidden Tunnel) + o Trading post do roteiro
    expect(onMap.length, 57);
    expect(onMap.where((t) => !t.id.contains('-poi-')).map((t) => t.id), ['ch2-s1-13']);
    final noCoords = guide.allTasks.where((t) => t.id.contains('-poi-') && !t.hasCoords);
    expect(noCoords.map((t) => t.name), ['Hidden Tunnel']);
    for (final t in onMap) {
      expect(t.lat!, inInclusiveRange(-60, 84), reason: t.name);
      expect(t.lng!, inInclusiveRange(-170, 140), reason: t.name);
    }
  });

  test('backup novo ida e volta, e códigos antigos continuam valendo', () {
    final ids = loadGuide().orderedIds;
    final done = {ids[0], ids[100], ids[300], ids.last};
    expect(decodeBackup(encodeBackup(done), ids), done);
    // quebras de linha coladas de apps de mensagem
    final code = encodeBackup(done);
    expect(decodeBackup('${code.substring(0, 10)}\n${code.substring(10)}', ids), done);

    // os 9 pontos que vieram com o mapa não existiam nos códigos antigos
    final v559 = [for (final id in ids) if (!_newMapPois.contains(id)) id];
    expect(v559.length, 559);

    // versão com 537 tarefas (antes dos pedidos do acampamento)
    final v537 = [for (final id in v559) if (!id.contains('-req-')) id];
    final old = {v537[5], v537[400], v537.last};
    expect(decodeBackup(legacyCode(v537, old), ids), old);

    // versão com 489 tarefas (antes dos pontos de interesse)
    final v489 = [for (final id in v537) if (!id.contains('-poi-')) id];
    expect(v489.length, 489);
    final older = {v489[1], v489.last};
    expect(decodeBackup(legacyCode(v489, older), ids), older);

    expect(() => decodeBackup('qualquer coisa', ids), throwsFormatException);
  });

  test('links de vídeo do YouTube', () {
    const v = Video(id: 'OY1kvZUyc0s', start: 558);
    expect(v.uri.toString(), 'https://www.youtube.com/watch?v=OY1kvZUyc0s&t=558s');
    expect(v.startLabel, '9:18');
    const link = Video(url: 'https://gamerant.com/x/', label: 'Guia');
    expect(link.isLink, isTrue);
    expect(link.uri.toString(), 'https://gamerant.com/x/');
  });
}
