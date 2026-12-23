import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/speco_icons.dart';
import '../../../core/theme/speco_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/components.dart';
import '../../export/application/export_controller.dart';
import '../../presets/domain/exam_preset.dart';
import '../../presets/presentation/preset_list_screen.dart';
import '../application/editor_controller.dart';
import '../domain/crop.dart';
import 'crop_stage.dart';

class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key});
  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  bool _adjust = false, _finishing = false;
  final _name = TextEditingController();
  final _date = TextEditingController();

  @override
  void initState() {
    super.initState();
    _syncStamp();
  }

  void _syncStamp() {
    final s = ref.read(editorProvider);
    _name.text = s?.stampName ?? '';
    _date.text = s?.stampDate ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _date.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    if (ref.read(editorProvider)?.touched ?? false) {
      final l = context.l10n;
      if (!await confirm(
        context,
        title: l.discardTitle,
        body: l.discardBody,
        yes: l.discard,
        no: l.keepEditing,
      )) {
        return;
      }
    }
    if (mounted) context.pop();
  }

  Future<void> _choose() async {
    final kind = ref.read(editorProvider)!.kind;
    final p = await choosePreset(
      context,
      filter: kind == DocumentKind.signature
          ? PresetFilter.signature
          : PresetFilter.photo,
    );
    if (p == null || !mounted) return;
    if (p.isPdf) {
      showNote(context, context.l10n.choosePresetHint);
      return;
    }
    ref.read(editorProvider.notifier).usePreset(p);
  }

  Future<void> _create() async {
    setState(() => _finishing = true);
    try {
      final r = await ref.read(editorProvider.notifier).finish();
      ref.read(resultProvider.notifier).show(r);
      if (mounted) context.push('/result?from=editor');
    } catch (_) {
      if (mounted) showNote(context, context.l10n.somethingWrong);
    } finally {
      if (mounted) setState(() => _finishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(editorProvider);
    if (s == null) return const Scaffold();
    final editor = ref.read(editorProvider.notifier);
    final l = context.l10n, p = s.preset;
    final media = MediaQuery.of(context);
    final stage = (media.size.height * .38).clamp(200.0, 420.0);
    final typing = media.viewInsets.bottom > 0;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _close();
      },
      child: Scaffold(
        bottomNavigationBar: typing
            ? null
            : ActionBar(
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: s.canCreate && !_finishing ? _create : null,
                    child: Text(l.createFile),
                  ),
                ),
              ),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ScreenHeader(
                title:
                    p?.title ??
                    (s.kind == DocumentKind.signature
                        ? l.cleanSignatureTool
                        : l.resizePhoto),
                close: true,
                onBack: _close,
                trailing: TextButton(
                  onPressed: s.touched
                      ? () {
                          editor.reset();
                          _syncStamp();
                        }
                      : null,
                  child: Text(l.reset),
                ),
              ),
              CropStage(height: typing ? stage * .6 : stage),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: p == null
                                    ? null
                                    : SpecPill(l.lockedSize(dimensionText(p))),
                              ),
                            ),
                            IconButton(
                              tooltip: l.rotate,
                              onPressed: editor.rotate,
                              icon: const Icon(SpecoIcons.rotateRight),
                            ),
                            IconButton(
                              tooltip: l.adjust,
                              isSelected: _adjust,
                              color: _adjust ? context.colors.primary : null,
                              onPressed: () =>
                                  setState(() => _adjust = !_adjust),
                              icon: const Icon(SpecoIcons.tune),
                            ),
                          ],
                        ),
                        if (_adjust) ...[
                          SpecoCard(
                            child: Column(
                              children: [
                                _slider(
                                  l.zoom,
                                  s.crop.zoom,
                                  1,
                                  Crop.maxZoom,
                                  '${s.crop.zoom.toStringAsFixed(1)}×',
                                  (v) =>
                                      editor.setCrop(s.crop.copyWith(zoom: v)),
                                ),
                                _slider(
                                  l.straighten,
                                  s.crop.tilt,
                                  -Crop.maxTilt,
                                  Crop.maxTilt,
                                  '${s.crop.tilt.toStringAsFixed(1)}°',
                                  (v) =>
                                      editor.setCrop(s.crop.copyWith(tilt: v)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (p == null) ...[
                          RowCard(
                            title: l.choosePreset,
                            subtitle: l.choosePresetHint,
                            leading: Icon(
                              kindIcon(s.kind),
                              color: context.colors.primary,
                            ),
                            onTap: _choose,
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (s.kind != DocumentKind.photo) ...[
                          ToggleCard(
                            title: l.cleanSignature,
                            subtitle: l.cleanHint,
                            value: s.clean,
                            onChanged: editor.setClean,
                            child: _strength(context, s, editor),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (s.encoded?.inkUnclear ?? false) ...[
                          NoticeCard(l.inkUnclear, warning: true),
                          const SizedBox(height: 10),
                        ],
                        if (s.failed) ...[
                          NoticeCard(l.somethingWrong, warning: true),
                          const SizedBox(height: 10),
                        ],
                        if (p != null) ...[
                          SizeCard(
                            window: p.window,
                            bytes: s.encoded?.bytes.length,
                            working: s.working,
                            onLess: s.target! > p.window.minBytes
                                ? () => editor.nudge(-1)
                                : null,
                            onMore: s.target! < p.window.maxBytes
                                ? () => editor.nudge(1)
                                : null,
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (s.kind == DocumentKind.photo)
                          ToggleCard(
                            title: l.strip,
                            subtitle: l.stripHint,
                            value: s.stampOn,
                            onChanged: (v) => editor.setStamp(on: v),
                            child: Column(
                              children: [
                                LabeledField(
                                  label: l.stripName,
                                  controller: _name,
                                  maxLength: 40,
                                  capitals: TextCapitalization.characters,
                                  error: s.stampReadable
                                      ? null
                                      : l.stripTooLong,
                                  onChanged: (v) => editor.setStamp(name: v),
                                ),
                                const SizedBox(height: 10),
                                LabeledField(
                                  label: l.stripDate,
                                  controller: _date,
                                  maxLength: 10,
                                  numeric: false,
                                  action: TextInputAction.done,
                                  onChanged: (v) => editor.setStamp(date: v),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _strength(
    BuildContext context,
    EditorState s,
    EditorController editor,
  ) {
    final muted = SpecoText.small.copyWith(color: context.colors.inkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(context.l10n.lighter, style: muted),
            Expanded(
              child: Slider(
                value: s.strength,
                onChanged: editor.setStrength,
                semanticFormatterCallback: (v) =>
                    '${context.l10n.darker} ${(v * 100).round()}%',
              ),
            ),
            Text(context.l10n.darker, style: muted),
          ],
        ),
        Text(context.l10n.holdOriginal, style: muted),
      ],
    );
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    String text,
    ValueChanged<double> onChanged,
  ) => Row(
    children: [
      SizedBox(width: 84, child: Text(label, style: SpecoText.small)),
      Expanded(
        child: Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          label: label,
          onChanged: onChanged,
          semanticFormatterCallback: (_) => '$label $text',
        ),
      ),
      SizedBox(
        width: 48,
        child: Text(
          text,
          textAlign: TextAlign.end,
          style: SpecoText.value.copyWith(fontSize: 13),
        ),
      ),
    ],
  );
}
