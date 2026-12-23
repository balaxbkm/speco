import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/gateways.dart';
import '../../../core/theme/speco_icons.dart';
import '../../../core/theme/speco_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/components.dart';
import '../../editor/application/editor_controller.dart';
import '../../editor/presentation/start_editor.dart';
import '../../monetization/application/monetization_service.dart';
import '../../pdf_merger/application/merge_controller.dart';
import '../../presets/domain/exam_preset.dart';
import '../../presets/presentation/preset_sheet.dart';
import '../application/export_controller.dart';
import '../domain/processed_result.dart';
import 'before_after.dart';

enum ResultOrigin { editor, merge, history }

String mediaMessage(BuildContext c, MediaFailure f, {required bool sharing}) =>
    switch (f) {
      MediaFailure.photosDenied => c.l10n.photosDenied,
      MediaFailure.noSpace => c.l10n.noSpace,
      _ => sharing ? c.l10n.shareFailed : c.l10n.saveFailed,
    };

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key, required this.origin});
  final ResultOrigin origin;
  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  bool _busy = false;
  final _shareKey = GlobalKey();

  Future<void> _run(bool sharing) async {
    final l = context.l10n;
    final export = ref.read(resultProvider.notifier);
    final isPdf = ref.read(resultProvider)!.preset.isPdf;
    setState(() => _busy = true);
    try {
      if (sharing) {
        final box = _shareKey.currentContext?.findRenderObject() as RenderBox?;
        await export.share(
          origin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        );
      } else if (await export.save() && mounted) {
        showNote(context, isPdf ? l.savedFile : l.savedPhotos);
      }
    } on MediaException catch (e) {
      if (mounted) {
        showNote(context, mediaMessage(context, e.reason, sharing: sharing));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeLimits(ProcessedResult r) async {
    if (widget.origin == ResultOrigin.merge) return context.pop();
    final p = await showPresetSheet(context, r.preset, editOnly: true);
    if (p == null || !mounted) return;
    ref.read(editorProvider.notifier).usePreset(p);
    context.pop();
  }

  Future<void> _chooseAnother(ProcessedResult r) async {
    if (widget.origin != ResultOrigin.editor) return context.go('/');
    setState(() => _busy = true);
    final o = await pickIntoEditor(ref, camera: false, preset: r.preset);
    if (!mounted) return;
    setState(() => _busy = false);
    if (o == null) return context.pop();
    if (o != PickOutcome.canceled) showNote(context, pickMessage(context, o));
  }

  Future<void> _done() async {
    final r = ref.read(resultProvider)!, l = context.l10n;
    // Shared files and files from history already count as kept.
    if (!r.saved &&
        !r.counted &&
        !await confirm(
          context,
          title: l.leaveTitle,
          body: l.leaveBody,
          yes: l.leave,
          no: l.stay,
        )) {
      return;
    }
    // The result has been on screen since before this tap.
    await ref.read(monetizationProvider.notifier).maybeShowInterstitial();
    if (mounted) context.go('/');
  }

  Future<void> _addToPdf(ProcessedResult r) async {
    final merge = ref.read(mergeProvider.notifier)..start();
    context.push('/merge');
    await merge.addImages([r.bytes]);
  }

  Future<void> _rename(ProcessedResult r) async {
    final text = TextEditingController(text: r.fileName);
    final l = context.l10n;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.rename),
        content: LabeledField(
          label: l.fileName,
          controller: text,
          suffix: '.${r.preset.format.extension}',
          maxLength: 80,
          autofocus: true,
          action: TextInputAction.done,
          onDone: () => Navigator.pop(context, text.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, text.text),
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (name != null) ref.read(resultProvider.notifier).rename(name);
  }

  @override
  Widget build(BuildContext context) {
    final r = ref.watch(resultProvider);
    if (r == null) return const Scaffold();
    final l = context.l10n, w = r.preset.window;
    final kb = kbText(r.bytes.length, window: w);
    return SpecoScaffold(
      title: r.isReady ? l.readyTitle : l.notReadyTitle,
      actions: r.isReady ? _readyActions(context, r) : _fixActions(context, r),
      children: [
        if (r.isReady)
          HeroCard(
            icon: SpecoIcons.checkCircleFill,
            eyebrow: l.portalReady,
            strongEyebrow: true,
            title: '$kb KB',
            titleStyle: SpecoText.readout.copyWith(fontSize: 32),
            body: r.preset.isOverridden || r.preset.isCustom
                ? l.matchesEdited(kbLabel(context, w))
                : l.matchesPreset(r.preset.title, kbLabel(context, w)),
          )
        else
          _FailCard(r),
        const SizedBox(height: 10),
        if (!r.isReady) ...[
          NoticeCard(
            (r.preset.isPdf ? l.cantReachPdf : l.cantReach)(
              trimNumber(w.maxKb),
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (r.preset.isPdf)
          _PdfStrip(r)
        else
          BeforeAfterSlider(
            before: r.before,
            after: r.bytes,
            aspect: r.width / r.height,
          ),
        if (r.before != null || r.sourceBytes != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                if (!r.preset.isPdf) Expanded(child: _tag(context, l.before)),
                Text(
                  l.sizeChange(sizeText(r.sourceBytes!), '$kb KB'),
                  style: SpecoText.small.copyWith(
                    color: context.colors.inkMuted,
                  ),
                ),
                if (!r.preset.isPdf)
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _tag(context, l.after),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        ValidationChecklist([
          if (r.preset.isPdf)
            CheckRow(
              l.pageSize,
              r.preset.pageSize!.label,
              r.pageCount == 0 ? l.exact : l.pdfPages(r.pageCount),
              SizeStatus.ready,
            )
          else
            CheckRow(
              l.dimensions,
              '${r.width}×${r.height} px',
              l.exact,
              r.sizeMatches ? SizeStatus.ready : SizeStatus.over,
            ),
          CheckRow(l.fileSize, '$kb KB', switch (r.sizeStatus) {
            SizeStatus.over => l.over,
            SizeStatus.under => l.under,
            SizeStatus.near => l.near,
            SizeStatus.ready =>
              w.minKb == 0 ? kbLabel(context, w) : rangeText(w),
          }, r.sizeStatus),
          CheckRow(
            l.format,
            r.preset.format.label,
            l.matches,
            SizeStatus.ready,
          ),
        ]),
        if (r.padded)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: InfoLine(
              (r.preset.isPdf ? l.paddedPdf : l.padded)(trimNumber(w.minKb)),
            ),
          ),
        if (r.enlarged)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: NoticeCard(
              l.enlarged('${r.width}×${r.height}'),
              warning: true,
            ),
          ),
        const SizedBox(height: 10),
        if (r.isReady)
          SpecoCard(
            onTap: () => _rename(r),
            semanticLabel: l.rename,
            child: Row(
              children: [
                Expanded(child: Text(r.fullName, style: SpecoText.fileName)),
                const SizedBox(width: 8),
                Icon(SpecoIcons.edit, size: 20, color: context.colors.inkMuted),
              ],
            ),
          ),
        const DisclaimerBanner(),
      ],
    );
  }

  Widget _tag(BuildContext context, String text) =>
      Text(text, style: SpecoText.label);

  Widget _readyActions(BuildContext context, ProcessedResult r) {
    final l = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ButtonPair(
          first: OutlinedButton.icon(
            key: _shareKey,
            onPressed: _busy ? null : () => _run(true),
            icon: const Icon(SpecoIcons.share),
            label: Text(l.share),
          ),
          second: FilledButton.icon(
            onPressed: _busy || r.saved ? null : () => _run(false),
            icon: Icon(r.saved ? SpecoIcons.check : SpecoIcons.download),
            label: Text(r.saved ? l.saved : l.save),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            if (!r.preset.isPdf)
              Expanded(
                child: TextButton(
                  onPressed: () => _addToPdf(r),
                  child: Text(l.addToPdf),
                ),
              ),
            Expanded(
              child: TextButton(onPressed: _done, child: Text(l.done)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _fixActions(BuildContext context, ProcessedResult r) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FilledButton.icon(
        onPressed: () => _changeLimits(r),
        icon: const Icon(SpecoIcons.tune),
        label: Text(context.l10n.changeLimitsAction),
      ),
      if (!r.preset.isPdf)
        TextButton(
          onPressed: _busy ? null : () => _chooseAnother(r),
          child: Text(context.l10n.chooseAnother),
        ),
    ],
  );
}

class _FailCard extends StatelessWidget {
  const _FailCard(this.r);
  final ProcessedResult r;
  @override
  Widget build(BuildContext context) {
    final c = context.colors, l = context.l10n, w = r.preset.window;
    final over = r.sizeStatus == SizeStatus.over;
    final gap = over
        ? r.bytes.length / 1000 - w.maxKb
        : w.minKb - r.bytes.length / 1000;
    final amount = ((gap * 10).ceil() / 10).toStringAsFixed(1);
    return SpecoCard(
      radius: Corner.hero,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(SpecoIcons.errorFill, size: 18, color: c.over),
              const SizedBox(width: 6),
              Text(
                statusText(context, r.sizeStatus),
                style: SpecoText.label.copyWith(
                  color: c.over,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Readout(
            kbText(r.bytes.length, window: w),
            color: c.over,
            unitColor: c.over,
          ),
          Text(
            over
                ? l.overBy(amount, trimNumber(w.maxKb))
                : l.underBy(amount, trimNumber(w.minKb)),
            style: SpecoText.small.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: 8),
          KbRuler(window: w, bytes: r.bytes.length),
        ],
      ),
    );
  }
}

class _PdfStrip extends StatelessWidget {
  const _PdfStrip(this.r);
  final ProcessedResult r;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 170,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: r.pages.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, i) => Container(
        width: 120,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: context.colors.hairline),
          borderRadius: BorderRadius.circular(Corner.tile),
        ),
        child: Image.memory(
          r.pages[i],
          cacheWidth: 360,
          semanticLabel: context.l10n.page(i + 1),
        ),
      ),
    ),
  );
}
