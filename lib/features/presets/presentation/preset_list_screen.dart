import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/speco_icons.dart';
import '../../../core/theme/speco_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/components.dart';
import '../../monetization/presentation/ad_slot.dart';
import '../../monetization/presentation/pro_sheet.dart';
import '../application/presets.dart';
import '../domain/exam_preset.dart';
import 'preset_sheet.dart';

enum PresetFilter { all, photo, signature, pdf, mine }

class PresetListScreen extends ConsumerStatefulWidget {
  const PresetListScreen({
    super.key,
    this.examId,
    this.focus = false,
    this.pickOnly = false,
    this.initial = PresetFilter.all,
  });

  final String? examId;
  final bool focus;

  /// Returns the tapped preset instead of opening its sheet.
  final bool pickOnly;
  final PresetFilter initial;

  @override
  ConsumerState<PresetListScreen> createState() => _PresetListScreenState();
}

class _PresetListScreenState extends ConsumerState<PresetListScreen> {
  final _query = TextEditingController();
  late PresetFilter _filter = widget.initial;
  final _target = GlobalKey();
  bool _scrolled = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _scrollToExam() {
    if (_scrolled || widget.examId == null) return;
    _scrolled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _target.currentContext;
      if (c != null) Scrollable.ensureVisible(c);
    });
  }

  void _tap(ExamPreset p) =>
      widget.pickOnly ? Navigator.pop(context, p) : showPresetSheet(context, p);

  void _create() {
    if (!ref.read(customPresetsProvider.notifier).canAdd) {
      showProSheet(context, limit: true);
      return;
    }
    context.push(
      '/my-presets/edit?name=${Uri.encodeQueryComponent(_query.text.trim())}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final all = ref.watch(examsProvider).value;
    final kind = switch (_filter) {
      PresetFilter.photo => DocumentKind.photo,
      PresetFilter.signature => DocumentKind.signature,
      PresetFilter.pdf => DocumentKind.pdf,
      _ => null,
    };
    final exams = _filter == PresetFilter.mine || all == null
        ? const <Exam>[]
        : searchExams(all, _query.text, kind: kind);
    final words = _query.text.trim().toLowerCase();
    final mine = [
      for (final p in ref.watch(customPresetsProvider))
        if ((kind == null || p.kind == kind) &&
            p.document.toLowerCase().contains(words))
          p,
    ];
    if (all != null) _scrollToExam();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ScreenHeader(title: l.examPresets),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                        child: Semantics(
                          label: l.search,
                          child: TextField(
                            controller: _query,
                            autofocus: widget.focus,
                            onChanged: (_) => setState(() {}),
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: l.searchHint,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  Corner.field,
                                ),
                                borderSide: BorderSide(
                                  color: context.colors.hairline,
                                ),
                              ),
                              prefixIcon: Icon(
                                SpecoIcons.search,
                                size: 22,
                                color: context.colors.inkMuted,
                              ),
                              suffixIcon: _query.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: l.clearSearch,
                                      onPressed: () => setState(_query.clear),
                                      icon: const Icon(
                                        SpecoIcons.close,
                                        size: 20,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                      ChoiceChips(
                        scroll: true,
                        options: {
                          PresetFilter.all: l.filterAll,
                          PresetFilter.photo: l.filterPhoto,
                          PresetFilter.signature: l.filterSignature,
                          PresetFilter.pdf: l.filterPdf,
                          PresetFilter.mine: l.filterMine,
                        },
                        selected: _filter,
                        onSelected: (f) => setState(() => _filter = f),
                      ),
                      Expanded(
                        // Not lazy: "open at this exam" needs every section
                        // laid out, and the list is short.
                        child: SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final e in exams) ...[
                                SectionTitle(
                                  key: e.id == widget.examId ? _target : null,
                                  e.name,
                                  note: e.note,
                                ),
                                for (final p in e.presets) _card(p),
                              ],
                              if (mine.isNotEmpty) ...[
                                SectionTitle(l.myPresets),
                                for (final p in mine) _card(p),
                              ],
                              if (all != null && exams.isEmpty && mine.isEmpty)
                                EmptyState(
                                  icon: SpecoIcons.search,
                                  title: words.isEmpty
                                      ? l.noMine
                                      : l.noResults(_query.text.trim()),
                                  body: l.noResultsBody,
                                  action: OutlinedButton(
                                    onPressed: _create,
                                    child: Text(l.createPreset),
                                  ),
                                ),
                              const DisclaimerBanner(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const AdSlot(),
          ],
        ),
      ),
    );
  }

  Widget _card(ExamPreset p) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: PresetCard(preset: p, onTap: () => _tap(p)),
  );
}

/// Lets the editor and the merger borrow the list.
Future<ExamPreset?> choosePreset(
  BuildContext context, {
  PresetFilter filter = PresetFilter.all,
}) => Navigator.of(context).push<ExamPreset>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => PresetListScreen(pickOnly: true, initial: filter),
  ),
);
