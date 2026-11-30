import 'package:flutter/widgets.dart';

import 'animals.dart';
import 'models.dart';
import 'progress_store.dart';

/// Disponibiliza o roteiro, o guia de animais e o progresso para toda a
/// árvore de widgets. Quem usa [AppScope.of] é reconstruído quando o
/// progresso muda.
class AppScope extends InheritedNotifier<ProgressStore> {
  const AppScope({
    super.key,
    required this.guide,
    required this.animals,
    required ProgressStore store,
    required super.child,
  }) : super(notifier: store);

  final Guide guide;
  final AnimalGuide animals;

  ProgressStore get store => notifier!;

  /// Use dentro de `build` (registra dependência).
  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  /// Use em callbacks (não registra dependência).
  static AppScope read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!;
}
