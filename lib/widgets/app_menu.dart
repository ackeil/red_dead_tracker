import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import 'common.dart';

/// Menu "⋮" com filtros, backup e informações do guia.
class AppMenu extends StatelessWidget {
  const AppMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).store;
    return PopupMenuButton<String>(
      tooltip: 'Opções',
      onSelected: (value) => _onSelected(context, value),
      itemBuilder: (_) => [
        CheckedPopupMenuItem(
          value: 'hide_done',
          checked: store.hideDone,
          child: const Text('Ocultar concluídas'),
        ),
        CheckedPopupMenuItem(
          value: 'hide_optional',
          checked: store.hideOptional,
          child: const Text('Ocultar itens fora dos 100%'),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(value: 'export', child: Text('Exportar progresso (backup)')),
        const PopupMenuItem(value: 'import', child: Text('Importar progresso')),
        const PopupMenuItem(value: 'reset', child: Text('Zerar progresso')),
        const PopupMenuDivider(),
        const PopupMenuItem(value: 'about', child: Text('Sobre o guia')),
      ],
    );
  }

  Future<void> _onSelected(BuildContext context, String value) async {
    final scope = AppScope.read(context);
    final store = scope.store;
    final ids = scope.guide.orderedIds;
    switch (value) {
      case 'hide_done':
        store.hideDone = !store.hideDone;
      case 'hide_optional':
        store.hideOptional = !store.hideOptional;
      case 'export':
        final code = store.exportCode(ids);
        await Clipboard.setData(ClipboardData(text: code));
        if (!context.mounted) return;
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Backup do progresso'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'O código abaixo já foi copiado. Guarde-o em algum lugar '
                  '(notas, e-mail, WhatsApp) e use “Importar progresso” para '
                  'restaurar em outro celular ou depois de reinstalar o app.',
                ),
                const SizedBox(height: 12),
                SelectableText(
                  code,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
            ],
          ),
        );
      case 'import':
        await _import(context);
      case 'reset':
        final ok = await confirm(
          context,
          title: 'Zerar progresso?',
          message: 'Todas as tarefas serão desmarcadas. Faça um backup antes se quiser.',
          action: 'Zerar',
        );
        if (ok) store.reset();
      case 'about':
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Sobre'),
            content: Text(
              'Roteiro baseado no “RDR2 100% Completion Strategy Guide”, de '
              '${scope.guide.author}. As tarefas e observações estão no idioma '
              'original do guia (inglês).\n\n'
              '${scope.guide.allTasks.length} tarefas · progresso salvo só neste celular.',
            ),
            actions: [
              TextButton(
                onPressed: () => openUrl(ctx, Uri.parse(scope.guide.source)),
                child: const Text('Abrir guia original'),
              ),
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
            ],
          ),
        );
    }
  }

  Future<void> _import(BuildContext context) async {
    final scope = AppScope.read(context);
    final controller = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    String? error;
    final restored = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Importar progresso'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Cole o código de backup. O progresso atual será substituído.'),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'RDR2-537-…',
                  errorText: error,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () {
                try {
                  final n = scope.store.importCode(controller.text, scope.guide.orderedIds);
                  Navigator.pop(ctx, n);
                } on FormatException catch (e) {
                  setState(() => error = e.message);
                }
              },
              child: const Text('Importar'),
            ),
          ],
        ),
      ),
    );
    if (restored != null) {
      messenger.showSnackBar(
        SnackBar(content: Text('Progresso restaurado: $restored tarefas concluídas.')),
      );
    }
  }
}
