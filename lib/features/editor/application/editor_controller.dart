import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../../../core/utils/format.dart';
import '../../export/domain/processed_result.dart';
import '../../presets/domain/exam_preset.dart';
import '../data/image_processor_service.dart';
import '../data/image_source.dart';
import '../domain/crop.dart';
import '../domain/stamp.dart';

final imageProcessorProvider = Provider((ref) => const ImageProcessorService());

class EditorState {
  const EditorState({
    required this.source,
    required this.kind,
    this.preset,
    this.crop = const Crop(),
    this.clean = false,
    this.strength = .5,
    this.stampOn = false,
    this.stampName = '',
    this.stampDate = '',
    this.target,
    this.encoded,
    this.cleanPreview,
    this.working = false,
    this.failed = false,
    this.stampReadable = true,
    this.touched = false,
  });

  final SourceImage source;

  /// What the user started from, before a preset is chosen.
  final DocumentKind kind;
  final ExamPreset? preset;
  final Crop crop;
  final bool clean, stampOn, working, failed, stampReadable, touched;
  final double strength;
  final String stampName, stampDate;
  final int? target;
  final EncodedImage? encoded;

  /// The finished file as a picture, shown while cleaning is on.
  final ui.Image? cleanPreview;

  double get aspect =>
      preset?.aspect ?? (kind == DocumentKind.signature ? 3.0 : 3.5 / 4.5);
  Stamp? get stamp => stampOn ? Stamp(name: stampName, date: stampDate) : null;

  /// Files over or under the limit still open the result screen, which
  /// explains what to change.
  bool get canCreate =>
      preset != null &&
      encoded != null &&
      !working &&
      !failed &&
      !encoded!.inkUnclear &&
      stampReadable;

  EditorState copyWith({
    Crop? crop,
    bool? clean,
    double? strength,
    bool? stampOn,
    String? stampName,
    String? stampDate,
    int? target,
    EncodedImage? encoded,
    ui.Image? cleanPreview,
    bool clearPreview = false,
    bool? working,
    bool? failed,
    bool? stampReadable,
    bool? touched,
  }) => EditorState(
    source: source,
    kind: kind,
    preset: preset,
    crop: crop ?? this.crop,
    clean: clean ?? this.clean,
    strength: strength ?? this.strength,
    stampOn: stampOn ?? this.stampOn,
    stampName: stampName ?? this.stampName,
    stampDate: stampDate ?? this.stampDate,
    target: target ?? this.target,
    encoded: encoded ?? this.encoded,
    cleanPreview: clearPreview ? null : cleanPreview ?? this.cleanPreview,
    working: working ?? this.working,
    failed: failed ?? this.failed,
    stampReadable: stampReadable ?? this.stampReadable,
    touched: touched ?? this.touched,
  );
}

final editorProvider = NotifierProvider<EditorController, EditorState?>(
  EditorController.new,
);

class EditorController extends Notifier<EditorState?> {
  Timer? _timer;
  int _run = 0;

  @override
  EditorState? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  /// Throws [UnreadableImage].
  Future<void> open(
    Uint8List bytes, {
    ExamPreset? preset,
    DocumentKind kind = DocumentKind.photo,
  }) async {
    final source = await decodeSource(bytes, maxEdge: decodeEdgeFor(preset));
    _start(source, preset, preset?.kind ?? kind);
  }

  void _start(SourceImage source, ExamPreset? preset, DocumentKind kind) {
    final s = EditorState(
      source: source,
      kind: kind,
      preset: preset,
      clean: kind == DocumentKind.signature,
      stampDate: dateText(DateTime.now()),
      target: preset?.window.defaultTarget,
    );
    state = s.copyWith(crop: s.crop.fitted(source.size, s.aspect));
    _schedule(now: true);
  }

  void reset() {
    final s = state;
    if (s != null) _start(s.source, s.preset, s.kind);
  }

  /// Picks or changes the rules and keeps the image and settings.
  void usePreset(ExamPreset p) {
    final s = state!;
    final next = EditorState(
      source: s.source,
      kind: p.kind,
      preset: p,
      crop: s.crop,
      clean: p.kind == s.kind ? s.clean : p.kind == DocumentKind.signature,
      strength: s.strength,
      stampOn: s.stampOn && p.kind == DocumentKind.photo,
      stampName: s.stampName,
      stampDate: s.stampDate,
      target: p.window.defaultTarget,
      touched: true,
    );
    state = next.copyWith(crop: s.crop.fitted(s.source.size, next.aspect));
    _schedule(now: true);
  }

  void setCrop(Crop c) {
    final s = state!;
    state = s.copyWith(
      crop: c.fitted(s.source.size, s.aspect),
      touched: true,
      clearPreview: true,
    );
    _schedule();
  }

  void pan(ui.Offset delta) =>
      setCrop(state!.crop.panned(delta, state!.source.size, state!.aspect));
  void rotate() => setCrop(state!.crop.copyWith(turns: state!.crop.turns + 1));

  void setClean(bool on) {
    state = state!.copyWith(clean: on, touched: true, clearPreview: true);
    _schedule(now: true);
  }

  void setStrength(double v) {
    state = state!.copyWith(strength: v, touched: true);
    _schedule();
  }

  void setStamp({bool? on, String? name, String? date}) {
    state = state!.copyWith(
      stampOn: on,
      stampName: name,
      stampDate: date,
      touched: true,
    );
    _schedule();
  }

  void nudge(int direction) {
    final s = state!, w = s.preset!.window;
    final step = math.max(500, (w.maxBytes - w.minBytes) ~/ 12);
    final from = s.encoded == null || s.encoded!.padded
        ? s.target!
        : direction > 0
        ? s.target!
        : math.min(s.target!, s.encoded!.bytes.length);
    final next = (from + step * direction).clamp(w.minBytes, w.maxBytes);
    state = s.copyWith(target: next, touched: true);
    _schedule();
  }

  /// Waits 250 ms after the last change before doing real work.
  void _schedule({bool now = false}) {
    _run++;
    _timer?.cancel();
    if (state?.preset == null) return;
    state = state!.copyWith(working: true, failed: false);
    _timer = Timer(
      now ? Duration.zero : const Duration(milliseconds: 250),
      _compute,
    );
  }

  Future<void> _compute() async {
    final run = _run, s = state!, p = s.preset!;
    try {
      final r = await renderCrop(
        s.source,
        s.crop,
        p.width,
        p.height,
        stamp: s.stamp,
      );
      final rgba = await rgbaOf(r.image);
      r.image.dispose();
      final e = await ref
          .read(imageProcessorProvider)
          .process(
            EncodeRequest(
              rgba: rgba,
              width: p.width,
              height: p.height,
              window: p.window,
              targetBytes: s.target,
              format: p.format,
              dpi: p.dpi,
              cleanStrength: s.clean ? s.strength : null,
            ),
          );
      final preview = s.clean ? (await decodeSource(e.bytes)).image : null;
      if (run != _run || !ref.mounted) return;
      state = state!.copyWith(
        encoded: e,
        working: false,
        cleanPreview: preview,
        clearPreview: preview == null,
        stampReadable: r.stampReadable,
      );
    } catch (_) {
      if (run == _run && ref.mounted) {
        state = state!.copyWith(working: false, failed: true);
      }
    }
  }

  Future<ProcessedResult> finish() async {
    final s = state!, p = s.preset!, e = s.encoded!;
    final info = p.format == OutputFormat.png
        ? img.PngDecoder().startDecode(e.bytes)
        : img.JpegDecoder().startDecode(e.bytes);
    final scale = math.min(1.0, 1000 / math.max(p.width, p.height));
    final before = await renderCrop(
      s.source,
      s.crop,
      math.max(1, (p.width * scale).round()),
      math.max(1, (p.height * scale).round()),
    );
    // Pixels of the original file that ended up inside the frame.
    final used =
        s.crop.frameHeight(s.source.size, s.aspect) *
        s.source.height /
        s.source.image.height;
    return ProcessedResult(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      bytes: e.bytes,
      preset: p,
      fileName: p.fileStem,
      width: info?.width ?? 0,
      height: info?.height ?? 0,
      padded: e.padded,
      enlarged: used < p.height * .75,
      before: before.image,
      sourceBytes: s.source.bytes,
      sourceWidth: s.source.width,
      sourceHeight: s.source.height,
    );
  }
}
