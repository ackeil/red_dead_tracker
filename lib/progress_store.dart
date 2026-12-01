import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup.dart';
import 'models.dart';

/// Guarda o progresso no próprio celular (SharedPreferences).
class ProgressStore extends ChangeNotifier {
  ProgressStore._(this._prefs)
      : _done = (_prefs.getStringList(_kDone) ?? const <String>[]).toSet(),
        _hideDone = _prefs.getBool(_kHideDone) ?? false,
        _hideOptional = _prefs.getBool(_kHideOptional) ?? false;

  static Future<ProgressStore> load() async =>
      ProgressStore._(await SharedPreferences.getInstance());

  static const _kDone = 'done_ids';
  static const _kHideDone = 'hide_done';
  static const _kHideOptional = 'hide_optional';

  final SharedPreferences _prefs;
  final Set<String> _done;
  bool _hideDone;
  bool _hideOptional;

  bool get hideDone => _hideDone;
  set hideDone(bool value) {
    _hideDone = value;
    _prefs.setBool(_kHideDone, value);
    notifyListeners();
  }

  bool get hideOptional => _hideOptional;
  set hideOptional(bool value) {
    _hideOptional = value;
    _prefs.setBool(_kHideOptional, value);
    notifyListeners();
  }

  bool isDone(String id) => _done.contains(id);

  /// Tarefa entra na contagem/lista (respeita "ocultar itens fora dos 100%").
  bool isCountable(Task t) => !(_hideOptional && t.optional);

  Iterable<Task> visible(Iterable<Task> tasks) => tasks.where(isCountable);

  int doneCount(Iterable<Task> tasks) =>
      tasks.where((t) => _done.contains(t.id)).length;

  void setDone(String id, bool value) {
    final changed = value ? _done.add(id) : _done.remove(id);
    if (changed) _commit();
  }

  void setMany(Iterable<String> ids, bool value) {
    if (value) {
      _done.addAll(ids);
    } else {
      _done.removeAll(ids);
    }
    _commit();
  }

  void reset() {
    _done.clear();
    _commit();
  }

  void _commit() {
    notifyListeners();
    _prefs.setStringList(_kDone, _done.toList()..sort());
  }

  /// Código de backup do progresso (ver [encodeBackup]).
  String exportCode() => encodeBackup(_done);

  /// Restaura um código de backup. Retorna quantas tarefas ficaram marcadas.
  /// Lança [FormatException] se o código for inválido.
  int importCode(String code, List<String> orderedIds) {
    final ids = decodeBackup(code, orderedIds);
    _done
      ..clear()
      ..addAll(ids);
    _commit();
    return ids.length;
  }
}
