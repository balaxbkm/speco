import 'dart:math' as math;

enum DocumentKind { photo, signature, thumb, declaration, pdf }

enum OutputFormat {
  jpeg('JPEG', 'jpg', 'image/jpeg'),
  png('PNG', 'png', 'image/png'),
  pdf('PDF', 'pdf', 'application/pdf');

  const OutputFormat(this.label, this.extension, this.mime);
  final String label, extension, mime;
}

enum PdfPageSize {
  a4('A4', 210, 297),
  letter('Letter', 215.9, 279.4);

  const PdfPageSize(this.label, this.widthMm, this.heightMm);
  final String label;
  final double widthMm, heightMm;
}

/// How the portal takes the photo. `live` portals capture it themselves.
enum PhotoCapture { none, upload, live, both }

enum LengthUnit {
  px,
  cm,
  mm;

  int toPx(double value, int dpi) => switch (this) {
    px => value.round(),
    cm => (value / 2.54 * dpi).round(),
    mm => (value / 25.4 * dpi).round(),
  };

  double fromPx(int value, int dpi) => switch (this) {
    px => value.toDouble(),
    cm => value * 2.54 / dpi,
    mm => value * 25.4 / dpi,
  };
}

/// A file-size rule in KB.
///
/// Portals disagree on whether a KB is 1,000 or 1,024 bytes, so the target
/// window is the part both agree on. If a rule is too narrow for that, the
/// 1,024-byte reading is used alone.
class KbWindow {
  const KbWindow(this.minKb, this.maxKb);
  final double minKb, maxKb;

  bool get _strict => minKb * 1024 < maxKb * 1000;
  int get minBytes => (minKb * 1024).ceil();
  int get maxBytes => (maxKb * (_strict ? 1000 : 1024)).floor();

  bool contains(int bytes) => bytes >= minBytes && bytes <= maxBytes;

  /// Auto-fit aims at 85% of the window, so normal results are comfortable.
  int get defaultTarget => minBytes + ((maxBytes - minBytes) * .85).round();

  SizeStatus status(int bytes) {
    if (bytes > maxBytes) return SizeStatus.over;
    if (bytes < minBytes) return SizeStatus.under;
    final edge = (maxKb - minKb) * 1000 * .05;
    final nearMin = minKb > 0 && bytes - minKb * 1000 < edge;
    return nearMin || maxKb * 1000 - bytes < edge
        ? SizeStatus.near
        : SizeStatus.ready;
  }

  @override
  bool operator ==(Object other) =>
      other is KbWindow && other.minKb == minKb && other.maxKb == maxKb;
  @override
  int get hashCode => Object.hash(minKb, maxKb);
}

enum SizeStatus {
  ready,
  near,
  over,
  under;

  /// Near the limit still passes.
  bool get passes => this == ready || this == near;
}

class ExamPreset {
  const ExamPreset({
    required this.id,
    required this.document,
    required this.kind,
    required this.format,
    required this.window,
    this.examId = '',
    this.examName = '',
    this.width = 0,
    this.height = 0,
    this.dpi,
    this.minPx,
    this.maxPx,
    this.sizeLabel,
    this.pageSize,
    this.photoCapture = PhotoCapture.none,
    this.checkNotice = false,
    this.suggestStamp = false,
    this.tips = const [],
    this.isCustom = false,
    this.changed = const {},
  });

  final String id, examId, examName, document;
  final DocumentKind kind;
  final OutputFormat format;
  final KbWindow window;

  /// Output size. Zero for PDF presets.
  final int width, height;
  final int? dpi, minPx, maxPx;
  final String? sizeLabel;
  final PdfPageSize? pageSize;
  final PhotoCapture photoCapture;
  final bool checkNotice, suggestStamp, isCustom;
  final List<String> tips;

  /// Fields the user changed for this export.
  final Set<SpecField> changed;

  static const defaultDpi = 200;
  bool get isPdf => format == OutputFormat.pdf;
  bool get isOverridden => changed.isNotEmpty;
  int get effectiveDpi => dpi ?? defaultDpi;
  double get aspect => width / height;

  /// "IBPS photo", or the name the user gave a custom preset.
  String get title {
    if (isCustom || examName.isEmpty) return document;
    final exam = examName.split(' / ').first;
    final keep =
        document.length > 1 && document[1] == document[1].toUpperCase();
    return '$exam ${keep ? document : document[0].toLowerCase() + document.substring(1)}';
  }

  String get fileStem {
    String clean(String s) => s
        .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final base = isCustom || examName.isEmpty
        ? clean(document)
        : '${clean(examName.split(' / ').first)}_${clean(document)}';
    final stem = base.isEmpty ? 'Speco' : base;
    return isPdf ? stem : '${stem}_${width}x$height';
  }

  factory ExamPreset.fromJson(
    Map<String, dynamic> j, {
    String examId = '',
    String examName = '',
    bool isCustom = false,
  }) {
    T pick<T extends Enum>(List<T> values, Object? name, T fallback) =>
        name == null
        ? fallback
        : values.firstWhere(
            (v) => v.name == name,
            orElse: () => throw FormatException('Unknown value "$name"'),
          );
    final format = pick(OutputFormat.values, j['format'], OutputFormat.jpeg);
    final p = ExamPreset(
      id: j['id'] as String,
      examId: examId,
      examName: examName,
      document: j['document'] as String,
      kind: pick(DocumentKind.values, j['kind'], DocumentKind.photo),
      format: format,
      window: KbWindow(
        (j['minKb'] as num? ?? 0).toDouble(),
        (j['maxKb'] as num).toDouble(),
      ),
      width: j['width'] as int? ?? 0,
      height: j['height'] as int? ?? 0,
      dpi: j['dpi'] as int?,
      minPx: j['minPx'] as int?,
      maxPx: j['maxPx'] as int?,
      sizeLabel: j['sizeLabel'] as String?,
      pageSize: format == OutputFormat.pdf
          ? pick(PdfPageSize.values, j['pageSize'], PdfPageSize.a4)
          : null,
      photoCapture: pick(
        PhotoCapture.values,
        j['photoCapture'],
        PhotoCapture.none,
      ),
      checkNotice: j['checkNotice'] as bool? ?? false,
      suggestStamp: j['suggestStamp'] as bool? ?? false,
      tips: [...?(j['tips'] as List?)?.cast<String>()],
      isCustom: isCustom,
      changed: {
        for (final f in (j['changed'] as List? ?? const []))
          pick(SpecField.values, f, SpecField.width),
      },
    );
    final error = p.problem;
    if (error != null) throw FormatException('${p.id}: ${error.name}');
    return p;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'document': document,
    'kind': kind.name,
    'format': format.name,
    'minKb': window.minKb,
    'maxKb': window.maxKb,
    if (!isPdf) 'width': width,
    if (!isPdf) 'height': height,
    'dpi': ?dpi,
    'minPx': ?minPx,
    'maxPx': ?maxPx,
    'sizeLabel': ?sizeLabel,
    'pageSize': ?pageSize?.name,
    'photoCapture': photoCapture.name,
    'checkNotice': checkNotice,
    'suggestStamp': suggestStamp,
    'tips': tips,
    if (changed.isNotEmpty) 'changed': [for (final f in changed) f.name],
  };

  SpecProblem? get problem => validateSpec(
    width: isPdf ? null : width,
    height: isPdf ? null : height,
    minKb: window.minKb,
    maxKb: window.maxKb,
  );

  /// Applies changes for one export. Typing the original value back clears
  /// its mark.
  ExamPreset withOverrides(SpecOverrides o) {
    final w = o.width ?? width, h = o.height ?? height;
    final lo = o.minKb ?? window.minKb, hi = o.maxKb ?? window.maxKb;
    return ExamPreset(
      id: id,
      examId: examId,
      examName: examName,
      document: document,
      kind: kind,
      format: format,
      window: KbWindow(lo, hi),
      width: w,
      height: h,
      dpi: dpi,
      minPx: minPx,
      maxPx: maxPx,
      sizeLabel: w == width && h == height ? sizeLabel : null,
      pageSize: o.pageSize ?? pageSize,
      photoCapture: photoCapture,
      checkNotice: checkNotice,
      suggestStamp: suggestStamp,
      tips: tips,
      isCustom: isCustom,
      changed: {
        ...changed,
        if (w != width) SpecField.width,
        if (h != height) SpecField.height,
        if (lo != window.minKb) SpecField.minKb,
        if (hi != window.maxKb) SpecField.maxKb,
        if ((o.pageSize ?? pageSize) != pageSize) SpecField.pageSize,
      },
    );
  }
}

enum SpecField { width, height, minKb, maxKb, pageSize }

class SpecOverrides {
  const SpecOverrides({
    this.width,
    this.height,
    this.minKb,
    this.maxKb,
    this.pageSize,
  });
  final int? width, height;
  final double? minKb, maxKb;
  final PdfPageSize? pageSize;
}

enum SpecProblem { size, minAboveMax, maxKb }

SpecProblem? validateSpec({
  int? width,
  int? height,
  required double minKb,
  required double maxKb,
}) {
  bool bad(int? v) => v != null && (v < 16 || v > 6000);
  if (bad(width) || bad(height)) return SpecProblem.size;
  if (maxKb < 2 || maxKb > 10240) return SpecProblem.maxKb;
  if (minKb < 0 || minKb >= maxKb) return SpecProblem.minAboveMax;
  return null;
}

class Exam {
  const Exam({
    required this.id,
    required this.name,
    required this.note,
    required this.aliases,
    required this.presets,
  });
  final String id, name, note;
  final List<String> aliases;
  final List<ExamPreset> presets;

  factory Exam.fromJson(Map<String, dynamic> j) => Exam(
    id: j['id'] as String,
    name: j['name'] as String,
    note: j['note'] as String? ?? '',
    aliases: [...?(j['aliases'] as List?)?.cast<String>()],
    presets: [
      for (final p in j['presets'] as List)
        ExamPreset.fromJson(
          p as Map<String, dynamic>,
          examId: j['id'] as String,
          examName: j['name'] as String,
        ),
    ],
  );

  bool matches(String word) =>
      name.toLowerCase().contains(word) ||
      note.toLowerCase().contains(word) ||
      aliases.any((a) => a.contains(word));
}

List<Exam> parseExams(Map<String, dynamic> json) {
  final version = json['schemaVersion'];
  if (version != 1) throw FormatException('Unsupported schema $version');
  final exams = [
    for (final e in json['exams'] as List)
      Exam.fromJson(e as Map<String, dynamic>),
  ];
  final ids = <String>{};
  for (final p in exams.expand((e) => e.presets)) {
    if (!ids.add(p.id)) throw FormatException('Duplicate preset ${p.id}');
  }
  return exams;
}

/// Every word must match the exam or the document, so "bank sign" finds the
/// IBPS signature.
List<Exam> searchExams(List<Exam> exams, String query, {DocumentKind? kind}) {
  final words = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  final out = <Exam>[];
  for (final e in exams) {
    final hits = [
      for (final p in e.presets)
        if ((kind == null || p.kind == kind) &&
            words.every(
              (w) => e.matches(w) || p.document.toLowerCase().contains(w),
            ))
          p,
    ];
    if (hits.isNotEmpty) {
      out.add(
        Exam(
          id: e.id,
          name: e.name,
          note: e.note,
          aliases: e.aliases,
          presets: hits,
        ),
      );
    }
  }
  return out;
}

/// Largest target-side length worth decoding for this output.
int decodeEdgeFor(ExamPreset? p) =>
    p == null || p.isPdf ? 3000 : math.max(3000, math.max(p.width, p.height));
