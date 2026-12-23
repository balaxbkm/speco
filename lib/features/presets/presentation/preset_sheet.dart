import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/theme/speco_icons.dart';
import '../../../core/theme/speco_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/components.dart';
import '../../editor/presentation/start_editor.dart';
import '../../monetization/application/monetization_service.dart';
import '../../monetization/presentation/pro_sheet.dart';
import '../../pdf_merger/application/merge_controller.dart';
import '../application/presets.dart';
import '../domain/exam_preset.dart';
import 'limits_form.dart';

const customSizePreset = ExamPreset(
  id: 'one-off',
  document: 'Custom',
  kind: DocumentKind.photo,
  format: OutputFormat.jpeg,
  window: KbWindow(0, 0),
  dpi: ExamPreset.defaultDpi,
  isCustom: true,
);

/// Shows a preset's rules and starts the job. With [editOnly] it just
/// returns the changed rules.
Future<ExamPreset?> showPresetSheet(
  BuildContext context,
  ExamPreset preset, {
  bool editOnly = false,
}) => showModalBottomSheet<ExamPreset>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => FractionallySizedBox(
    heightFactor: .94,
    child: PresetSheet(preset: preset, editOnly: editOnly),
  ),
);

class PresetSheet extends ConsumerStatefulWidget {
  const PresetSheet({super.key, required this.preset, this.editOnly = false});
  final ExamPreset preset;
  final bool editOnly;
  @override
  ConsumerState<PresetSheet> createState() => _PresetSheetState();
}

class _PresetSheetState extends ConsumerState<PresetSheet> {
  late final _blank =
      widget.preset.id == customSizePreset.id && widget.preset.width == 0;
  late final _limits = LimitsController(widget.preset, blank: _blank);
  late bool _open = widget.editOnly || _blank || widget.preset.isOverridden;
  String? _problem;
  bool _busy = false;

  @override
  void dispose() {
    _limits.dispose();
    super.dispose();
  }

  ExamPreset? get _current {
    final o = _limits.value;
    if (o == null) return null;
    final p = widget.preset.withOverrides(o);
    if (!_blank) return p;
    // A one-off size has no original rules to be different from.
    return ExamPreset.fromJson({
      ...p.toJson()..remove('changed'),
      'document': 'Custom',
    }, isCustom: true);
  }

  Future<void> _pick(bool camera) async {
    final p = _current;
    if (p == null) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    final router = GoRouter.of(context), navigator = Navigator.of(context);
    final error = await pickIntoEditor(ref, camera: camera, preset: p);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (error) {
      case null:
        navigator.pop();
        router.push('/editor');
      case PickOutcome.canceled:
        break;
      case final e:
        setState(() => _problem = pickMessage(context, e));
    }
  }

  void _addPages() {
    ref.read(mergeProvider.notifier).start(_current);
    final router = GoRouter.of(context);
    Navigator.pop(context);
    router.push('/merge');
  }

  Future<void> _saveMine() async {
    final p = _current;
    if (p == null) return;
    final custom = ref.read(customPresetsProvider.notifier);
    if (!custom.canAdd) return showProSheet(context, limit: true);
    final router = GoRouter.of(context);
    Navigator.pop(context);
    router.push('/my-presets/edit', extra: (preset: p, isNew: true));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _limits,
    builder: (context, _) {
      final l = context.l10n, base = widget.preset;
      final now = _current ?? base;
      final edited = !_blank && (_limits.valid ? now.isOverridden : true);
      return ScaffoldMessenger(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(
            children: [
              ScreenHeader(
                title: _blank ? l.customSize : base.title,
                close: true,
                onBack: () => Navigator.pop(context),
                trailing: edited
                    ? TextButton(onPressed: _limits.reset, child: Text(l.reset))
                    : null,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  children: [
                    if (!_blank) ...[
                      SpecoCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        child: Column(
                          children: [
                            if (now.isPdf)
                              _spec(
                                l.pageSize,
                                now.pageSize!.label,
                                now.changed.contains(SpecField.pageSize),
                              )
                            else
                              _spec(
                                l.dimensions,
                                '${dimensionText(now)} px',
                                now.changed.contains(SpecField.width) ||
                                    now.changed.contains(SpecField.height),
                              ),
                            _spec(
                              l.fileSize,
                              '${rangeText(now.window)} KB',
                              now.changed.contains(SpecField.minKb) ||
                                  now.changed.contains(SpecField.maxKb),
                            ),
                            _spec(l.format, now.format.label, false),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (base.checkNotice)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: SpecPill(
                            l.checkNotice,
                            tone: PillTone.warning,
                          ),
                        ),
                      ),
                    if (!_open)
                      RowCard(
                        title: l.changeLimits,
                        subtitle: l.changeLimitsHint,
                        leading: const Icon(SpecoIcons.tune),
                        onTap: () => setState(() => _open = true),
                      )
                    else ...[
                      if (!_blank) SectionTitle(l.changeLimits),
                      LimitsForm(_limits, markEdits: !_blank),
                      if (!widget.editOnly) ...[
                        const SizedBox(height: 12),
                        RowCard(
                          title: l.saveAsPreset,
                          subtitle: ref.watch(monetizationProvider).isPro
                              ? l.presetsUnlimited
                              : l.presetsUsed(
                                  ref.watch(customPresetsProvider).length,
                                  AdConfig.freePresetLimit,
                                ),
                          leading: const Icon(SpecoIcons.edit),
                          onTap: _limits.valid ? _saveMine : null,
                        ),
                      ],
                    ],
                    const SizedBox(height: 12),
                    if (base.photoCapture == PhotoCapture.live ||
                        base.photoCapture == PhotoCapture.both)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InfoLine(
                          base.photoCapture == PhotoCapture.live
                              ? l.liveNotice
                              : l.bothNotice,
                          icon: SpecoIcons.schedule,
                        ),
                      ),
                    if (base.tips.isNotEmpty) ...[
                      SectionTitle(l.tips),
                      for (final t in base.tips)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InfoLine(t, icon: SpecoIcons.check),
                        ),
                    ],
                    if (!base.isCustom) const DisclaimerBanner(),
                  ],
                ),
              ),
              if (_problem != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: NoticeCard(_problem!, warning: true),
                ),
              ActionBar(child: _actions(context)),
            ],
          ),
        ),
      );
    },
  );

  Widget _actions(BuildContext context) {
    final l = context.l10n, ok = _limits.valid && !_busy;
    if (widget.editOnly) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: ok ? () => Navigator.pop(context, _current) : null,
          child: Text(l.apply),
        ),
      );
    }
    if (widget.preset.isPdf) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: ok ? _addPages : null,
          icon: const Icon(SpecoIcons.add),
          label: Text(l.addPages),
        ),
      );
    }
    return ButtonPair(
      first: OutlinedButton.icon(
        onPressed: ok ? () => _pick(true) : null,
        icon: const Icon(SpecoIcons.photoCamera),
        label: Text(l.camera),
      ),
      second: FilledButton.icon(
        onPressed: ok ? () => _pick(false) : null,
        icon: const Icon(SpecoIcons.image),
        label: Text(l.gallery),
      ),
    );
  }

  Widget _spec(String label, String value, bool edited) => MergeSemantics(
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: SpecoText.body.copyWith(color: context.colors.inkMuted),
            ),
          ),
          if (edited)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Text(
                context.l10n.edited,
                style: SpecoText.small.copyWith(color: context.colors.inkMuted),
              ),
            ),
          SpecPill(value, tone: edited ? PillTone.edited : PillTone.neutral),
        ],
      ),
    ),
  );
}
