import 'dart:io';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/gateways.dart';
import '../../history/application/history.dart';
import '../../monetization/application/monetization_service.dart';
import '../domain/processed_result.dart';

final resultProvider = NotifierProvider<ExportController, ProcessedResult?>(
  ExportController.new,
);

class ExportController extends Notifier<ProcessedResult?> {
  @override
  ProcessedResult? build() => null;

  void show(ProcessedResult r) => state = r;

  void rename(String name) {
    final r = state;
    if (r == null) return;
    // People often type the extension too.
    final ext = RegExp(
      r.preset.format.extension == 'jpg'
          ? r'\.jpe?g\s*$'
          : '\\.${r.preset.format.extension}\\s*\$',
      caseSensitive: false,
    );
    final next = safeFileName(name.replaceAll(ext, ''), fallback: r.fileName);
    if (next == r.fileName) return;
    // A new name is a new file on the phone, so allow saving it again.
    final renamed = r.copyWith(fileName: next, saved: false);
    state = renamed;
    if (r.counted) {
      ref.read(historyProvider.notifier).rename(r.id, renamed.fullName);
    }
  }

  /// Throws [MediaException]. Returns false if the user backed out.
  Future<bool> save() async {
    final r = state!;
    final media = ref.read(mediaProvider);
    if (r.preset.isPdf) {
      if (!await media.savePdf(r.bytes, r.fullName)) return false;
    } else {
      await media.saveImage(await _tempFile(r));
    }
    if (state?.id == r.id) state = state!.copyWith(saved: true);
    await _count(r);
    return true;
  }

  Future<bool> share({Rect? origin}) async {
    final r = state!;
    final file = await _tempFile(r);
    if (!await ref
        .read(mediaProvider)
        .share(file, r.preset.format.mime, origin)) {
      return false;
    }
    await _count(r);
    return true;
  }

  Future<File> _tempFile(ProcessedResult r) async {
    try {
      final dir = Directory(
        '${(await ref.read(mediaProvider).temp()).path}/share',
      );
      if (dir.existsSync()) await dir.delete(recursive: true);
      await dir.create(recursive: true);
      return await File('${dir.path}/${r.fullName}')
          .writeAsBytes(r.bytes, flush: true);
    } on FileSystemException catch (e) {
      throw MediaException(
        e.osError?.errorCode == 28 ? MediaFailure.noSpace : MediaFailure.failed,
      );
    }
  }

  /// Saving and sharing the same result counts once.
  Future<void> _count(ProcessedResult r) async {
    final now = state;
    if (now == null || now.id != r.id || now.counted) return;
    state = now.copyWith(counted: true);
    await ref.read(monetizationProvider.notifier).recordExport();
    try {
      await ref.read(historyProvider.notifier).add(now);
    } on FileSystemException {
      // The user already has the file. Losing a history copy is harmless.
    }
  }
}
