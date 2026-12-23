import 'package:material_ui/material_ui.dart';

import '../../../core/utils/format.dart';
import '../../../core/widgets/components.dart';
import '../domain/exam_preset.dart';

double? parseNumber(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

/// Editable size and KB fields, shared by the preset sheet and the preset
/// form. Owns the text; [value] is null while anything is invalid.
class LimitsController extends ChangeNotifier {
  LimitsController(this.base, {bool blank = false}) : _pdf = base.isPdf {
    dpi = base.effectiveDpi;
    if (blank) {
      minKb.text = '';
      maxKb.text = '';
    } else {
      _fill();
    }
  }

  final ExamPreset base;
  final width = TextEditingController();
  final height = TextEditingController();
  final minKb = TextEditingController();
  final maxKb = TextEditingController();
  LengthUnit unit = LengthUnit.px;
  late PdfPageSize page = base.pageSize ?? PdfPageSize.a4;
  late int dpi;
  bool _pdf;
  int? _w, _h;

  bool get pdf => _pdf;
  set pdf(bool v) {
    _pdf = v;
    notifyListeners();
  }

  void _fill() {
    _w = base.width;
    _h = base.height;
    _writeSize();
    minKb.text = trimNumber(base.window.minKb);
    maxKb.text = trimNumber(base.window.maxKb);
    page = base.pageSize ?? PdfPageSize.a4;
  }

  void _writeSize() {
    String f(int? px) {
      if (px == null) return '';
      final v = unit.fromPx(px, dpi);
      return unit == LengthUnit.px
          ? '$px'
          : v
                .toStringAsFixed(unit == LengthUnit.cm ? 2 : 1)
                .replaceAll(RegExp(r'\.?0+$'), '');
    }

    width.text = f(_w);
    height.text = f(_h);
  }

  void reset() {
    unit = LengthUnit.px;
    _fill();
    notifyListeners();
  }

  void setUnit(LengthUnit u) {
    unit = u;
    _writeSize();
    notifyListeners();
  }

  void setPage(PdfPageSize p) {
    page = p;
    notifyListeners();
  }

  void setDpi(int v) {
    dpi = v;
    typed();
  }

  /// Pixels stay the source of truth, so switching units loses nothing.
  void typed() {
    int? px(TextEditingController c) {
      final v = parseNumber(c.text);
      return v == null || !v.isFinite || v.abs() > 1e6
          ? null
          : unit.toPx(v, dpi);
    }

    _w = px(width);
    _h = px(height);
    notifyListeners();
  }

  int? get pxWidth => _w;
  int? get pxHeight => _h;
  double? get _min => minKb.text.trim().isEmpty ? 0 : parseNumber(minKb.text);
  double? get _max => parseNumber(maxKb.text);

  bool get complete =>
      (_pdf || (_w != null && _h != null)) && _min != null && _max != null;

  SpecProblem? get problem {
    if (!_pdf) {
      for (final v in [_w, _h]) {
        if (v != null && (v < 16 || v > 6000)) return SpecProblem.size;
      }
    }
    final lo = _min, hi = _max;
    if (hi == null || lo == null) return null;
    return validateSpec(minKb: lo, maxKb: hi);
  }

  bool get valid => complete && problem == null;

  SpecOverrides? get value => !valid
      ? null
      : SpecOverrides(
          width: _pdf ? null : _w,
          height: _pdf ? null : _h,
          minKb: _min,
          maxKb: _max,
          pageSize: _pdf ? page : null,
        );

  bool widthEdited() => _w != base.width;
  bool heightEdited() => _h != base.height;
  bool minEdited() => _min != base.window.minKb;
  bool maxEdited() => _max != base.window.maxKb;

  @override
  void dispose() {
    for (final c in [width, height, minKb, maxKb]) {
      c.dispose();
    }
    super.dispose();
  }
}

class LimitsForm extends StatelessWidget {
  const LimitsForm(this.controller, {super.key, this.markEdits = true});
  final LimitsController controller;
  final bool markEdits;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final c = controller, l = context.l10n;
      final problem = c.problem;
      final sizeBad = problem == SpecProblem.size;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (c.pdf)
            SegmentedChoice(
              options: {for (final p in PdfPageSize.values) p: p.label},
              selected: c.page,
              onSelected: c.setPage,
            )
          else ...[
            SegmentedChoice(
              options: {for (final u in LengthUnit.values) u: u.name},
              selected: c.unit,
              onSelected: c.setUnit,
            ),
            const SizedBox(height: 12),
            _pair(
              LabeledField(
                label: l.width,
                controller: c.width,
                suffix: c.unit.name,
                numeric: true,
                edited: markEdits && c.widthEdited(),
                onChanged: (_) => c.typed(),
              ),
              LabeledField(
                label: l.height,
                controller: c.height,
                suffix: c.unit.name,
                numeric: true,
                edited: markEdits && c.heightEdited(),
                onChanged: (_) => c.typed(),
              ),
            ),
            if (sizeBad)
              _Error(l.errSize)
            else if (c.unit != LengthUnit.px &&
                c.pxWidth != null &&
                c.pxHeight != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l.atDpi('${c.pxWidth}×${c.pxHeight}', c.dpi)),
              ),
          ],
          const SizedBox(height: 12),
          _pair(
            LabeledField(
              label: l.minKb,
              controller: c.minKb,
              suffix: 'KB',
              numeric: true,
              edited: markEdits && c.minEdited(),
              onChanged: (_) => c.typed(),
            ),
            LabeledField(
              label: l.maxKb,
              controller: c.maxKb,
              suffix: 'KB',
              numeric: true,
              edited: markEdits && c.maxEdited(),
              onChanged: (_) => c.typed(),
              action: TextInputAction.done,
            ),
          ),
          if (problem != null && !sizeBad)
            _Error(problemText(context, problem)),
        ],
      );
    },
  );

  Widget _pair(Widget a, Widget b) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: a),
      const SizedBox(width: 12),
      Expanded(child: b),
    ],
  );
}

class _Error extends StatelessWidget {
  const _Error(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).colorScheme.error,
        ),
      ),
    ),
  );
}
