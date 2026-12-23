import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/gateways.dart';
import '../../../core/theme/speco_icons.dart';
import '../../../core/theme/speco_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/components.dart';
import '../../export/application/export_controller.dart';
import '../../export/presentation/result_screen.dart';
import '../application/history.dart';
import '../domain/history_entry.dart';

Future<bool> _load(BuildContext context, WidgetRef ref, HistoryEntry e) async {
  final r = await ref.read(historyProvider.notifier).open(e);
  if (r == null) {
    if (context.mounted) showNote(context, context.l10n.fileMissing);
    return false;
  }
  // Repeats of an old file do not count towards the ad schedule.
  ref.read(resultProvider.notifier).show(r.copyWith(counted: true));
  return true;
}

Future<void> openHistory(
  BuildContext context,
  WidgetRef ref,
  HistoryEntry e,
) async {
  if (await _load(context, ref, e) && context.mounted) {
    context.push('/result?from=history');
  }
}

class HistoryCard extends StatelessWidget {
  const HistoryCard(this.entry, {super.key, this.onTap, this.menu});
  final HistoryEntry entry;
  final VoidCallback? onTap;
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, l = context.l10n, e = entry;
    final status = e.preset.window.status(e.bytes);
    final muted = SpecoText.small.copyWith(color: c.inkMuted);
    final size = [
      Text(
        '${kbText(e.bytes, window: e.preset.window)} KB',
        style: SpecoText.value,
      ),
      if (status.passes)
        Text(l.portalReady, style: SpecoText.small.copyWith(color: c.ready)),
    ];
    return SpecoCard(
      onTap: onTap,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Corner.tile),
            child: Container(
              width: 44,
              height: 44,
              color: c.container,
              child: Image.file(
                File(e.thumbPath),
                fit: BoxFit.cover,
                cacheWidth: 132,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) =>
                    Icon(kindIcon(e.preset.kind), color: c.primary),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.title, style: SpecoText.card),
                if (menu != null)
                  Text(
                    e.fileName,
                    style: SpecoText.fileName.copyWith(
                      fontSize: 13,
                      color: c.inkMuted,
                    ),
                  ),
                Text(
                  menu != null
                      ? '${dateText(e.time)}, ${TimeOfDay.fromDateTime(e.time).format(context)}'
                      : e.preset.isPdf
                      ? e.preset.pageSize!.label
                      : '${e.width}×${e.height} px',
                  style: muted,
                ),
                if (menu != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: size,
                    ),
                  ),
              ],
            ),
          ),
          if (menu == null) ...[
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: size),
          ],
          ?menu,
        ],
      ),
    );
  }
}

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Future<void> _act(
    BuildContext context,
    WidgetRef ref,
    HistoryEntry e,
    int action,
  ) async {
    switch (action) {
      case 0:
        if (!await _load(context, ref, e)) return;
        try {
          await ref.read(resultProvider.notifier).share();
        } on MediaException catch (x) {
          if (context.mounted) {
            showNote(context, mediaMessage(context, x.reason, sharing: true));
          }
        }
      case 1:
        await openHistory(context, ref, e);
      case 2:
        await ref.read(historyProvider.notifier).remove(e);
        if (context.mounted) showNote(context, context.l10n.historyDeleted);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final list = ref.watch(historyProvider).value;
    return SpecoScaffold(
      title: l.history,
      trailing: list?.isNotEmpty ?? false
          ? TextButton(
              onPressed: () async {
                if (await confirm(
                  context,
                  title: l.clearAllTitle,
                  body: l.clearAllBody,
                  yes: l.clearAll,
                  no: l.cancel,
                )) {
                  await ref.read(historyProvider.notifier).clear();
                }
              },
              child: Text(l.clearAll),
            )
          : null,
      children: [
        if (list != null && list.isEmpty)
          EmptyState(icon: SpecoIcons.history, title: l.historyEmpty),
        for (final e in list ?? const <HistoryEntry>[])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: HistoryCard(
              e,
              onTap: () => openHistory(context, ref, e),
              menu: PopupMenuButton<int>(
                tooltip: l.moreOptions(e.fileName),
                icon: const Icon(SpecoIcons.moreVert),
                onSelected: (a) => _act(context, ref, e, a),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 0, child: Text(l.share)),
                  PopupMenuItem(value: 1, child: Text(l.exportAgain)),
                  PopupMenuItem(value: 2, child: Text(l.delete)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
