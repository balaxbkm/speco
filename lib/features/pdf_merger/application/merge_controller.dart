import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/gateways.dart';
import '../../editor/data/image_source.dart';
import '../../export/domain/processed_result.dart';
import '../../presets/domain/exam_preset.dart';
import '../data/pdf_builder_service.dart';
import '../domain/pdf_job.dart';

final pdfBuilderProvider = Provider((ref) => const PdfBuilderService());

const _plainPdf = ExamPreset(
  id: 'plain-pdf',
  document: 'Merged',
  kind: DocumentKind.pdf,
  format: OutputFormat.pdf,
  window: KbWindow(0, 300),
  pageSize: PdfPageSize.a4,
  isCustom: true,
);

class MergeState {
  const MergeState({
    this.preset = _plainPdf,
    this.pages = const [],
    this.result,
    this.working = false,
    this.adding = false,
    this.failed = false,
  });
  final ExamPreset preset;
  final List<PdfPageItem> pages;
  final PdfResult? result;
  final bool working, adding, failed;

  bool get isPlain => preset.id == _plainPdf.id;

  MergeState copyWith({
    ExamPreset? preset,
    List<PdfPageItem>? pages,
    PdfResult? result,
    bool clearResult = false,
    bool? working,
    bool? adding,
    bool? failed,
  }) => MergeState(
    preset: preset ?? this.preset,
    pages: pages ?? this.pages,
    result: clearResult ? null : result ?? this.result,
    working: working ?? this.working,
    adding: adding ?? this.adding,
    failed: failed ?? this.failed,
  );
}

final mergeProvider = NotifierProvider<MergeController, MergeState>(
  MergeController.new,
);

class MergeController extends Notifier<MergeState> {
  Timer? _timer;
  int _run = 0, _nextId = 0;

  @override
  MergeState build() {
    ref.onDispose(() => _timer?.cancel());
    return const MergeState();
  }

  void start([ExamPreset? preset]) {
    _timer?.cancel();
    _run++;
    state = MergeState(preset: preset ?? _plainPdf);
  }

  void usePreset(ExamPreset p) {
    state = state.copyWith(preset: p);
    _schedule();
  }

  void setMax(double maxKb) {
    final p = state.preset;
    final min = p.window.minKb < maxKb ? p.window.minKb : 0.0;
    usePreset(p.withOverrides(SpecOverrides(minKb: min, maxKb: maxKb)));
  }

  /// Returns how many images could not be read.
  Future<int> addImages(List<Uint8List> files) async {
    var bad = 0;
    state = state.copyWith(adding: true);
    try {
      for (final f in files) {
        try {
          final s = await decodeSource(f, maxEdge: 2400);
          final rgba = await rgbaOf(s.image);
          final w = s.image.width, h = s.image.height;
          s.image.dispose();
          await _append(rgba, w, h, f.length);
        } on UnreadableImage {
          bad++;
        }
      }
    } finally {
      state = state.copyWith(adding: false);
    }
    _schedule();
    return bad;
  }

  /// Returns how many PDFs could not be read.
  Future<int> addPdfs(List<Uint8List> files) async {
    var bad = 0;
    state = state.copyWith(adding: true);
    try {
      for (final f in files) {
        try {
          await for (final p in ref.read(mediaProvider).pdfPages(f)) {
            await _append(p.rgba, p.width, p.height, f.length);
          }
        } on MediaException {
          bad++;
        }
      }
    } finally {
      state = state.copyWith(adding: false);
    }
    _schedule();
    return bad;
  }

  Future<void> _append(Uint8List rgba, int w, int h, int source) async {
    final jpeg = await Isolate.run(() => encodeWorkingJpeg(rgba, w, h));
    state = state.copyWith(
      pages: [
        ...state.pages,
        PdfPageItem(id: _nextId++, jpeg: jpeg, sourceBytes: source),
      ],
    );
  }

  void rotate(int id) =>
      _setPages([for (final p in state.pages) p.id == id ? p.rotated() : p]);

  void move(int from, int to) {
    if (from == to || to < 0 || to >= state.pages.length) return;
    final next = [...state.pages];
    next.insert(to, next.removeAt(from));
    _setPages(next);
  }

  ({PdfPageItem page, int at}) remove(int id) {
    final at = state.pages.indexWhere((p) => p.id == id);
    final page = state.pages[at];
    _setPages([...state.pages]..removeAt(at));
    return (page: page, at: at);
  }

  void restore(PdfPageItem page, int at) => _setPages(
    [...state.pages]..insert(at.clamp(0, state.pages.length), page),
  );

  void _setPages(List<PdfPageItem> pages) {
    state = state.copyWith(pages: pages);
    _schedule();
  }

  void _schedule() {
    final run = ++_run;
    _timer?.cancel();
    if (state.pages.isEmpty) {
      state = state.copyWith(clearResult: true, working: false);
      return;
    }
    state = state.copyWith(working: true, failed: false);
    _timer = Timer(const Duration(milliseconds: 250), () async {
      try {
        final r = await ref
            .read(pdfBuilderProvider)
            .build(
              PdfJob(
                pages: state.pages,
                window: state.preset.window,
                pageSize: state.preset.pageSize ?? PdfPageSize.a4,
              ),
            );
        if (run == _run && ref.mounted) {
          state = state.copyWith(result: r, working: false);
        }
      } catch (_) {
        if (run == _run && ref.mounted) {
          state = state.copyWith(working: false, failed: true);
        }
      }
    });
  }

  ProcessedResult finish() {
    final r = state.result!;
    return ProcessedResult(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      bytes: r.bytes,
      preset: state.preset,
      fileName: state.preset.fileStem,
      padded: r.padded,
      pages: r.previews,
      sourceBytes: state.pages.fold<int>(0, (s, p) => s + p.sourceBytes),
    );
  }
}
