import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/theme/speco_icons.dart';
import '../../../core/theme/speco_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/components.dart';
import '../../monetization/application/monetization_service.dart';
import '../../monetization/presentation/pro_sheet.dart';
import '../application/presets.dart';
import '../domain/exam_preset.dart';
import 'limits_form.dart';
import 'preset_sheet.dart';

class MyPresetsScreen extends ConsumerWidget {
  const MyPresetsScreen({super.key});

  void _new(BuildContext context, WidgetRef ref) =>
      ref.read(customPresetsProvider.notifier).canAdd
      ? context.push('/my-presets/edit')
      : showProSheet(context, limit: true);

  void _act(BuildContext context, WidgetRef ref, ExamPreset p, int action) {
    final custom = ref.read(customPresetsProvider.notifier);
    final l = context.l10n;
    switch (action) {
      case 0:
        context.push('/my-presets/edit', extra: (preset: p, isNew: false));
      case 1:
        final copy = ExamPreset.fromJson({
          ...p.toJson(),
          'id': custom.newId(),
          'document': l.copyOf(p.document),
        }, isCustom: true);
        if (!custom.save(copy)) showProSheet(context, limit: true);
      case 2:
        final at = custom.remove(p.id);
        showNote(
          context,
          l.presetDeleted,
          action: l.undo,
          onAction: () => custom.save(p, at: at),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final list = ref.watch(customPresetsProvider);
    final isPro = ref.watch(monetizationProvider).isPro;
    return SpecoScaffold(
      title: l.myPresets,
      actions: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => _new(context, ref),
          icon: const Icon(SpecoIcons.add),
          label: Text(l.newPreset),
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            isPro
                ? l.presetsUnlimited
                : l.freeCount(list.length, AdConfig.freePresetLimit),
            style: SpecoText.small.copyWith(color: context.colors.inkMuted),
          ),
        ),
        if (list.isEmpty)
          EmptyState(
            icon: SpecoIcons.collectionsBookmark,
            title: l.noMine,
            body: l.myPresetsEmpty,
          ),
        for (final p in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PresetCard(
              preset: p,
              onTap: () => showPresetSheet(context, p),
              trailing: PopupMenuButton<int>(
                tooltip: l.moreOptions(p.document),
                icon: const Icon(SpecoIcons.moreVert),
                onSelected: (a) => _act(context, ref, p, a),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 0, child: Text(l.edit)),
                  PopupMenuItem(value: 1, child: Text(l.duplicate)),
                  PopupMenuItem(value: 2, child: Text(l.delete)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class PresetFormScreen extends ConsumerStatefulWidget {
  const PresetFormScreen({super.key, this.from, this.isNew = true, this.name});

  /// Starting values. Edited in place unless [isNew].
  final ExamPreset? from;
  final bool isNew;
  final String? name;
  @override
  ConsumerState<PresetFormScreen> createState() => _PresetFormScreenState();
}

class _PresetFormScreenState extends ConsumerState<PresetFormScreen> {
  late final _limits = LimitsController(
    widget.from ?? customSizePreset,
    blank: widget.from == null,
  );
  late final _name = TextEditingController(
    text: widget.name ?? widget.from?.title ?? '',
  );
  late final _dpi = TextEditingController(
    text: widget.from?.dpi?.toString() ?? '',
  );
  late DocumentKind _kind = widget.from?.kind ?? DocumentKind.photo;
  late OutputFormat _format = widget.from == null || widget.from!.isPdf
      ? OutputFormat.jpeg
      : widget.from!.format;
  bool _tried = false;

  @override
  void dispose() {
    _limits.dispose();
    _name.dispose();
    _dpi.dispose();
    super.dispose();
  }

  int? get _dpiValue => int.tryParse(_dpi.text.trim());
  bool get _dpiOk =>
      _dpi.text.trim().isEmpty ||
      (_dpiValue != null && _dpiValue! >= 50 && _dpiValue! <= 600);

  void _save() {
    setState(() => _tried = true);
    final o = _limits.value;
    if (_name.text.trim().isEmpty || o == null || !_dpiOk) return;
    final custom = ref.read(customPresetsProvider.notifier);
    final pdf = _kind == DocumentKind.pdf;
    final preset = ExamPreset(
      id: widget.isNew ? custom.newId() : widget.from!.id,
      document: _name.text.trim(),
      kind: _kind,
      format: pdf ? OutputFormat.pdf : _format,
      window: KbWindow(o.minKb!, o.maxKb!),
      width: pdf ? 0 : o.width!,
      height: pdf ? 0 : o.height!,
      dpi: pdf ? null : _dpiValue,
      pageSize: pdf ? o.pageSize : null,
      isCustom: true,
    );
    if (!custom.save(preset)) {
      showProSheet(context, limit: true);
      return;
    }
    showNote(context, context.l10n.presetSaved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pdf = _kind == DocumentKind.pdf;
    return SpecoScaffold(
      title: widget.isNew ? l.newPreset : l.editPreset,
      close: true,
      actions: SizedBox(
        width: double.infinity,
        child: FilledButton(onPressed: _save, child: Text(l.save)),
      ),
      children: [
        LabeledField(
          label: l.presetName,
          controller: _name,
          hint: l.presetNameHint,
          maxLength: 40,
          capitals: TextCapitalization.sentences,
          error: _tried && _name.text.trim().isEmpty ? l.nameRequired : null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        SectionTitle(l.type),
        ChoiceChips(
          options: {
            DocumentKind.photo: l.filterPhoto,
            DocumentKind.signature: l.filterSignature,
            DocumentKind.thumb: l.typeThumb,
            DocumentKind.pdf: l.typePdf,
          },
          selected: _kind == DocumentKind.declaration ? null : _kind,
          onSelected: (k) => setState(() {
            _kind = k;
            _limits.pdf = k == DocumentKind.pdf;
          }),
        ),
        const SizedBox(height: 8),
        SectionTitle(pdf ? l.pageSize : l.dimensions),
        LimitsForm(_limits, markEdits: false),
        ListenableBuilder(
          listenable: _limits,
          builder: (context, _) => !_tried || _limits.complete
              ? const SizedBox()
              : Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    l.required,
                    style: SpecoText.small.copyWith(color: context.colors.over),
                  ),
                ),
        ),
        if (!pdf) ...[
          const SizedBox(height: 8),
          SectionTitle(l.format),
          SegmentedChoice(
            options: {
              OutputFormat.jpeg: OutputFormat.jpeg.label,
              OutputFormat.png: OutputFormat.png.label,
            },
            selected: _format,
            onSelected: (f) => setState(() => _format = f),
          ),
          if (_format == OutputFormat.png)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: InfoLine(l.pngHint),
            ),
          const SizedBox(height: 12),
          LabeledField(
            label: l.dpiTag,
            controller: _dpi,
            suffix: 'DPI',
            numeric: true,
            action: TextInputAction.done,
            error: _dpiOk ? null : l.dpiError,
            onChanged: (_) => setState(() {
              if (_dpiOk) {
                _limits.setDpi(_dpiValue ?? ExamPreset.defaultDpi);
              }
            }),
          ),
        ],
      ],
    );
  }
}
