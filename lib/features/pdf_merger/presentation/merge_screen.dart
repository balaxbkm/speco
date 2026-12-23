import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/gateways.dart';
import '../../../core/theme/speco_icons.dart';
import '../../../core/theme/speco_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/components.dart';
import '../../export/application/export_controller.dart';
import '../../presets/presentation/limits_form.dart';
import '../../presets/presentation/preset_list_screen.dart';
import '../application/merge_controller.dart';
import '../domain/pdf_job.dart';

const _sizes = [100.0, 200.0, 300.0, 500.0];

class MergeScreen extends ConsumerWidget {
  const MergeScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final pdf = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RowCard(
                title: l.addScans,
                leading: const Icon(SpecoIcons.image),
                onTap: () => Navigator.pop(context, false),
              ),
              const SizedBox(height: 8),
              RowCard(
                title: l.addPdf,
                leading: const Icon(SpecoIcons.pictureAsPdf),
                onTap: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ),
      ),
    );
    if (pdf == null) return;
    final media = ref.read(mediaProvider);
    final merge = ref.read(mergeProvider.notifier);
    try {
      final bad = pdf
          ? await merge.addPdfs(await media.pickPdfs())
          : await merge.addImages(await media.pickImages());
      if (bad > 0 && context.mounted) {
        showNote(
          context,
          pdf ? l.cantOpenPdf : '${l.cantOpen}. ${l.cantOpenBody}',
        );
      }
    } catch (_) {
      if (context.mounted) showNote(context, l.somethingWrong);
    }
  }

  Future<void> _other(BuildContext context, WidgetRef ref) async {
    final text = TextEditingController();
    final l = context.l10n;
    final v = await showDialog<double>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final n = parseNumber(text.text);
          final ok = n != null && n >= 2 && n <= 10240;
          return AlertDialog(
            title: Text(l.maxSizeKb),
            content: LabeledField(
              label: l.maxKb,
              controller: text,
              suffix: 'KB',
              numeric: true,
              autofocus: true,
              action: TextInputAction.done,
              error: text.text.isEmpty || ok ? null : l.errMax,
              onDone: ok ? () => Navigator.pop(context, n) : null,
              onChanged: (_) => setState(() {}),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l.cancel),
              ),
              TextButton(
                onPressed: ok ? () => Navigator.pop(context, n) : null,
                child: Text(l.apply),
              ),
            ],
          );
        },
      ),
    );
    if (v != null) ref.read(mergeProvider.notifier).setMax(v);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(mergeProvider);
    final merge = ref.read(mergeProvider.notifier);
    final l = context.l10n, w = s.preset.window;
    final ready = s.ready;
    final screen = SpecoScaffold(
      title: l.mergePdf,
      trailing: TextButton(
        onPressed: ready ? () => context.push('/merge/preview') : null,
        child: Text(l.preview),
      ),
      actions: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: ready
              ? () {
                  ref.read(resultProvider.notifier).show(merge.finish());
                  context.push('/result?from=merge');
                }
              : null,
          child: Text(l.createPdf(s.pages.length)),
        ),
      ),
      children: [
        RowCard(
          leading: const IconTile(SpecoIcons.pictureAsPdf),
          title: s.isPlain ? l.noPdfPreset : s.preset.title,
          subtitle:
              '${l.portrait(s.preset.pageSize!.label)}, ${kbLabel(context, w)}',
          onTap: () async {
            final p = await choosePreset(context, filter: PresetFilter.pdf);
            if (p == null) return;
            if (p.isPdf) {
              merge.usePreset(p);
            } else if (context.mounted) {
              showNote(context, l.typePdf);
            }
          },
        ),
        const SizedBox(height: 10),
        if (s.pages.isEmpty && !s.adding)
          EmptyState(icon: SpecoIcons.pictureAsPdf, title: l.mergeEmpty)
        else
          _PageGrid(
            pages: s.pages,
            onMove: merge.move,
            onRotate: merge.rotate,
            onRemove: (id) {
              final gone = merge.remove(id);
              showNote(
                context,
                l.pageRemoved,
                action: l.undo,
                onAction: () => merge.restore(gone.page, gone.at),
              );
            },
          ),
        const SizedBox(height: 10),
        _AddButton(
          label: s.adding ? l.readingPages : l.addPages,
          onTap: s.adding ? null : () => _add(context, ref),
        ),
        const SizedBox(height: 10),
        Text(
          l.reorderHint,
          style: SpecoText.small.copyWith(color: context.colors.inkMuted),
        ),
        SectionTitle(l.maxSizeKb),
        ChoiceChips<double>(
          options: {
            for (final v in _sizes) v: trimNumber(v),
            if (!_sizes.contains(w.maxKb)) w.maxKb: trimNumber(w.maxKb),
            -1: l.otherSize,
          },
          selected: w.maxKb,
          onSelected: (v) => v < 0 ? _other(context, ref) : merge.setMax(v),
        ),
        const SizedBox(height: 10),
        if (s.pages.isNotEmpty)
          SizeCard(
            window: w,
            bytes: s.failed ? null : s.result?.bytes.length,
            working: s.working,
            steppers: false,
          ),
        if (s.failed) ...[
          const SizedBox(height: 10),
          NoticeCard(l.somethingWrong, warning: true),
        ] else if (ready && s.result!.hardToRead) ...[
          const SizedBox(height: 10),
          NoticeCard(l.hardToRead, warning: true),
        ],
      ],
    );
    return PopScope(
      canPop: !s.unsaved && !s.adding,
      onPopInvokedWithResult: (popped, _) async {
        if (popped) return;
        if (await confirm(
              context,
              title: l.discardPdfTitle,
              body: l.discardPdfBody,
              yes: l.discard,
              no: l.keepEditing,
            ) &&
            context.mounted) {
          merge.start();
          context.pop();
        }
      },
      child: screen,
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, this.onTap});
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Dashes(context.colors.outline),
    child: SizedBox(
      width: double.infinity,
      child: TextButton.icon(
        style: TextButton.styleFrom(minimumSize: const Size(48, 52)),
        onPressed: onTap,
        icon: const Icon(SpecoIcons.add, size: 20),
        label: Text(label),
      ),
    ),
  );
}

class _Dashes extends CustomPainter {
  _Dashes(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(.5),
          const Radius.circular(Corner.card),
        ),
      );
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 7) {
        canvas.drawPath(m.extractPath(d, math.min(d + 4, m.length)), p);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashes o) => o.color != color;
}

class _PageGrid extends StatelessWidget {
  const _PageGrid({
    required this.pages,
    required this.onMove,
    required this.onRotate,
    required this.onRemove,
  });
  final List<PdfPageItem> pages;
  final void Function(int from, int to) onMove;
  final ValueChanged<int> onRotate, onRemove;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = math.max(2, (box.maxWidth + 8) ~/ 108);
      final width = (box.maxWidth - 8 * (columns - 1)) / columns;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, p) in pages.indexed)
            DragTarget<int>(
              onWillAcceptWithDetails: (d) => d.data != i,
              onAcceptWithDetails: (d) => onMove(d.data, i),
              builder: (context, over, _) {
                final tile = _tile(context, i, p, width, over.isNotEmpty);
                return LongPressDraggable<int>(
                  data: i,
                  feedback: Material(
                    elevation: 2,
                    borderRadius: BorderRadius.circular(Corner.card),
                    child: _tile(context, i, p, width, false),
                  ),
                  childWhenDragging: Opacity(opacity: .3, child: tile),
                  child: tile,
                );
              },
            ),
        ],
      );
    },
  );

  Widget _tile(
    BuildContext context,
    int i,
    PdfPageItem p,
    double width,
    bool over,
  ) {
    final c = context.colors, l = context.l10n;
    return Container(
      width: width,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(Corner.card),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Corner.card),
        border: Border.all(
          color: over ? c.primary : c.hairline,
          width: over ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Semantics(
            label: l.page(i + 1),
            image: true,
            customSemanticsActions: {
              if (i > 0)
                CustomSemanticsAction(label: l.moveEarlier): () =>
                    onMove(i, i - 1),
              if (i < pages.length - 1)
                CustomSemanticsAction(label: l.moveLater): () =>
                    onMove(i, i + 1),
            },
            child: Stack(
              children: [
                Container(
                  height: width * 1.05,
                  width: double.infinity,
                  color: c.container,
                  padding: const EdgeInsets.all(8),
                  child: RotatedBox(
                    quarterTurns: p.turns,
                    child: Image.memory(
                      p.jpeg,
                      cacheWidth: 330,
                      gaplessPlayback: true,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                Positioned(
                  left: 6,
                  top: 6,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 22),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: c.custom,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        '${i + 1}',
                        textAlign: TextAlign.center,
                        style: SpecoText.pill.copyWith(color: c.onCustom),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: l.rotatePage(i + 1),
                onPressed: () => onRotate(p.id),
                icon: Icon(SpecoIcons.rotateRight, size: 20, color: c.inkMuted),
              ),
              IconButton(
                tooltip: l.removePage(i + 1),
                onPressed: () => onRemove(p.id),
                icon: Icon(SpecoIcons.close, size: 20, color: c.inkMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The exact page pictures that go into the PDF, zoomable.
class PdfPreviewScreen extends ConsumerStatefulWidget {
  const PdfPreviewScreen({super.key});
  @override
  ConsumerState<PdfPreviewScreen> createState() => _PdfPreviewScreenState();
}

class _PdfPreviewScreenState extends ConsumerState<PdfPreviewScreen> {
  final _pages = PageController();
  int _at = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int d) => _pages.animateToPage(
    _at + d,
    duration: Motion.settle,
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(mergeProvider), l = context.l10n;
    final list = s.result?.previews ?? const [];
    final page = s.preset.pageSize!;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: l.preview, close: true),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: InfoLine(l.previewNote),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: list.length,
                onPageChanged: (i) => setState(() => _at = i),
                itemBuilder: (context, i) => InteractiveViewer(
                  maxScale: 5,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: AspectRatio(
                        aspectRatio: page.widthMm / page.heightMm,
                        child: Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(8),
                          child: Image.memory(
                            list[i],
                            semanticLabel: l.page(i + 1),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context)
                      .previousPageTooltip,
                  onPressed: _at > 0 ? () => _go(-1) : null,
                  icon: const Icon(SpecoIcons.arrowBack),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    '${_at + 1} / ${list.length}',
                    style: SpecoText.value,
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).nextPageTooltip,
                  onPressed: _at < list.length - 1 ? () => _go(1) : null,
                  icon: const Icon(SpecoIcons.arrowForward),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
