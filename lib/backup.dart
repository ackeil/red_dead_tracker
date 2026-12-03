import 'dart:convert';
import 'dart:io' show gzip;

/// Códigos de backup do progresso.
///
/// Formato atual (`RDR2v2-…`): lista dos IDs concluídos, compactada com gzip
/// e em base64. Não depende da quantidade nem da ordem das tarefas, então
/// continua válido quando o app ganha novas seções.
///
/// Formato antigo (`RDR2-<n>-…`): 1 bit por tarefa, na ordem do roteiro.
/// Ainda é aceito na importação para as versões com 489 e 537 tarefas.
const _v2Prefix = 'RDR2v2-';

/// Tarefas que entraram depois que o formato antigo deixou de ser gerado.
/// Não existiam em nenhum código `RDR2-<n>-…`, então saem da ordem usada
/// para decodificá-los.
const _addedAfterV1 = {
  // pontos de interesse que vieram com o mapa interativo
  'ch6-poi-13',
  'ep-poi-16', 'ep-poi-17', 'ep-poi-18', 'ep-poi-19',
  'ep-poi-20', 'ep-poi-21', 'ep-poi-22', 'ep-poi-23',
};

String encodeBackup(Iterable<String> doneIds) {
  final ids = doneIds.toList()..sort();
  final packed = gzip.encode(utf8.encode(ids.join(',')));
  return '$_v2Prefix${base64Url.encode(packed)}';
}

/// Decodifica [code] e devolve os IDs concluídos que existem em [orderedIds]
/// (todas as tarefas atuais, na ordem do roteiro).
/// Lança [FormatException] com uma mensagem em português se o código não servir.
Set<String> decodeBackup(String code, List<String> orderedIds) {
  // Apps de mensagem às vezes quebram o código em várias linhas.
  final text = code.replaceAll(RegExp(r'\s'), '');
  final valid = orderedIds.toSet();

  final v2 = RegExp(r'RDR2v2-([A-Za-z0-9_\-=]+)').firstMatch(text);
  if (v2 != null) {
    final String raw;
    try {
      raw = utf8.decode(gzip.decode(base64Url.decode(v2.group(1)!)));
    } catch (_) {
      throw const FormatException('Código inválido ou incompleto.');
    }
    return raw.split(',').where(valid.contains).toSet();
  }

  final v1 = RegExp(r'RDR2-(\d+)-([A-Za-z0-9_\-=]+)').firstMatch(text);
  if (v1 == null) throw const FormatException('Código inválido.');
  final n = int.parse(v1.group(1)!);

  // Ordens das versões antigas: antes dos pedidos do acampamento (537
  // tarefas) e antes dos pontos de interesse (489 tarefas).
  final legacy = [for (final id in orderedIds) if (!_addedAfterV1.contains(id)) id];
  final candidates = [
    legacy,
    [for (final id in legacy) if (!id.contains('-req-')) id],
    [for (final id in legacy) if (!id.contains('-req-') && !id.contains('-poi-')) id],
  ];
  List<String>? order;
  for (final c in candidates) {
    if (c.length == n) {
      order = c;
      break;
    }
  }
  if (order == null) {
    throw const FormatException('Esse código é de uma versão do app que não foi reconhecida.');
  }

  final List<int> bytes;
  try {
    bytes = base64Url.decode(v1.group(2)!);
  } on FormatException {
    throw const FormatException('Código inválido.');
  }
  if (bytes.length * 8 < n) throw const FormatException('Código incompleto.');
  return {
    for (var i = 0; i < n; i++)
      if (bytes[i >> 3] & (1 << (i & 7)) != 0) order[i],
  };
}
