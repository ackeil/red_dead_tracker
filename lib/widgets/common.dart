import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models.dart';

double ratio(int done, int total) => total == 0 ? 0 : done / total;

/// 99,9% aparece como 99%, só mostra 100% quando estiver tudo feito.
String percent(int done, int total) => '${(ratio(done, total) * 100).floor()}%';

const serif = TextStyle(fontFamily: 'serif', fontWeight: FontWeight.w700);

class CategoryStyle {
  const CategoryStyle(this.icon, this.color);
  final IconData icon;
  final Color color;
}

CategoryStyle categoryStyle(String activity) {
  final a = activity.toLowerCase();
  bool has(String s) => a.contains(s);
  if (a.startsWith('non 100')) {
    return const CategoryStyle(Icons.more_horiz, Color(0xFF8D8478));
  }
  if (has('story')) return const CategoryStyle(Icons.auto_stories, Color(0xFFE0645C));
  if (has('stranger')) return const CategoryStyle(Icons.help_outline, Color(0xFFE0B04F));
  if (has('legendary fish') || has('fishing')) {
    return const CategoryStyle(Icons.phishing, Color(0xFF5FB0E3));
  }
  if (has('legendary animal')) return const CategoryStyle(Icons.pets, Color(0xFFD08A4A));
  if (has('exotic')) return const CategoryStyle(Icons.local_florist, Color(0xFFD97BB8));
  if (has('herbalist')) return const CategoryStyle(Icons.grass, Color(0xFF86C062));
  if (has('survivalist')) return const CategoryStyle(Icons.forest, Color(0xFF5FB592));
  if (has('master hunter') || has('hunting request')) {
    return const CategoryStyle(Icons.track_changes, Color(0xFFC29A5E));
  }
  if (has('horseman')) return const CategoryStyle(Icons.speed, Color(0xFFB98B67));
  if (has('weapons expert') || has('sharpshooter')) {
    return const CategoryStyle(Icons.gps_fixed, Color(0xFFE07A55));
  }
  if (has('weapon')) return const CategoryStyle(Icons.construction, Color(0xFFA8A8A8));
  if (has('gambler')) return const CategoryStyle(Icons.casino, Color(0xFF9F8CD6));
  if (has('bandit') || has('robbery')) {
    return const CategoryStyle(Icons.attach_money, Color(0xFF79C97D));
  }
  if (has('bounty')) return const CategoryStyle(Icons.gavel, Color(0xFFCFAA3A));
  if (has('explorer')) return const CategoryStyle(Icons.explore, Color(0xFF63B5AC));
  if (has('item request')) {
    return const CategoryStyle(Icons.card_giftcard, Color(0xFFE57F84));
  }
  if (has('point of interest')) {
    return const CategoryStyle(Icons.travel_explore, Color(0xFF4DB6C9));
  }
  if (has('shack') || has('hideout')) {
    return const CategoryStyle(Icons.cabin, Color(0xFFB0958B));
  }
  if (has('bones') || has('carving') || has('dreamcatcher') || has('cigarette')) {
    return const CategoryStyle(Icons.diamond_outlined, Color(0xFF9DB3BE));
  }
  if (has('mail')) return const CategoryStyle(Icons.mail_outline, Color(0xFF9DB3BE));
  return const CategoryStyle(Icons.star_outline, Color(0xFFC0B29A));
}

/// Etiqueta pequena e colorida.
class Tag extends StatelessWidget {
  const Tag({super.key, required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(36),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(110)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Anel de progresso com o percentual no meio.
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.done, required this.total, this.size = 52});

  final int done;
  final int total;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final complete = total > 0 && done >= total;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: ratio(done, total),
              strokeWidth: 5,
              backgroundColor: scheme.surfaceContainerHighest,
              color: complete ? Colors.green.shade400 : scheme.primary,
            ),
          ),
          complete
              ? Icon(Icons.check, color: Colors.green.shade400)
              : Text(
                  percent(done, total),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
        ],
      ),
    );
  }
}

Future<void> openUrl(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Não foi possível abrir o link.')),
    );
  }
}

Future<void> openVideo(BuildContext context, Video video) =>
    openUrl(context, video.uri);

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(action)),
      ],
    ),
  );
  return result ?? false;
}
