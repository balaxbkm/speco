import 'package:flutter/widgets.dart';

import '../../features/presets/domain/exam_preset.dart';
import '../../l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// "20", "4.5". Drops a useless ".0".
String trimNumber(double v) =>
    v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

/// File size in KB of 1,000 bytes, as phones show it.
///
/// Rounded away from the limit, so a file that is over never reads as equal.
String kbText(int bytes, {KbWindow? window}) {
  final kb = bytes / 1000;
  final digits = kb < 100 ? 1 : 0;
  final f = digits == 1 ? 10 : 1;
  final v = switch (window?.status(bytes)) {
    SizeStatus.over => (kb * f).ceil() / f,
    SizeStatus.under => (kb * f).floor() / f,
    _ => (kb * f).round() / f,
  };
  return v.toStringAsFixed(digits);
}

String sizeText(int bytes) => bytes >= 1000000
    ? '${(bytes / 1000000).toStringAsFixed(1)} MB'
    : '${kbText(bytes)} KB';

String rangeText(KbWindow w) => w.minKb == 0
    ? '0–${trimNumber(w.maxKb)}'
    : '${trimNumber(w.minKb)}–${trimNumber(w.maxKb)}';

String kbLabel(BuildContext c, KbWindow w) => w.minKb == 0
    ? c.l10n.upToKb(trimNumber(w.maxKb))
    : c.l10n.rangeKb(rangeText(w));

String dimensionText(ExamPreset p) => '${p.width}×${p.height}';

String problemText(BuildContext c, SpecProblem p) => switch (p) {
  SpecProblem.size => c.l10n.errSize,
  SpecProblem.minAboveMax => c.l10n.errMin,
  SpecProblem.maxKb => c.l10n.errMax,
};

String dateText(DateTime d) =>
    '${'${d.day}'.padLeft(2, '0')}-${'${d.month}'.padLeft(2, '0')}-${d.year}';
