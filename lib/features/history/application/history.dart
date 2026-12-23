import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/gateways.dart';
import '../../../core/storage/prefs.dart';
import '../../export/domain/processed_result.dart';
import '../domain/history_entry.dart';

final historyProvider = AsyncNotifierProvider<History, List<HistoryEntry>>(
  History.new,
);

/// Copies of finished files, in the app's private folder.
class History extends AsyncNotifier<List<HistoryEntry>> {
  static const _key = 'history.entries';
  static const _limit = 50;
  late String _folder;

  @override
  Future<List<HistoryEntry>> build() async {
    final prefs = ref.watch(prefsProvider);
    final root = await ref.watch(mediaProvider).storage();
    _folder = '${root.path}/exports';
    await Directory(_folder).create(recursive: true);
    final out = <HistoryEntry>[];
    for (final s in prefs.getStringList(_key) ?? const <String>[]) {
      try {
        out.add(
          HistoryEntry.fromJson(jsonDecode(s) as Map<String, dynamic>, _folder),
        );
      } catch (_) {}
    }
    return out;
  }

  Future<void> add(ProcessedResult r) async {
    final list = await future;
    if (list.any((e) => e.id == r.id)) return;
    final json = HistoryEntry(
      id: r.id,
      fileName: r.fullName,
      title: r.preset.title,
      preset: r.preset,
      bytes: r.bytes.length,
      width: r.width,
      height: r.height,
      pages: r.pageCount,
      time: DateTime.now(),
    ).toJson();
    final entry = HistoryEntry.fromJson(json, _folder);
    await File(entry.path).writeAsBytes(r.bytes, flush: true);
    if (r.preset.isPdf && r.pages.isNotEmpty) {
      await File(entry.thumbPath).writeAsBytes(r.pages.first);
    }
    final next = [entry, ...list];
    for (final old in next.skip(_limit)) {
      await _deleteFiles(old);
    }
    await _store(next.take(_limit).toList());
  }

  Future<void> rename(String id, String fileName) async => _store([
    for (final e in await future)
      e.id == id
          ? HistoryEntry.fromJson({
              ...e.toJson(),
              'fileName': fileName,
            }, _folder)
          : e,
  ]);

  Future<void> remove(HistoryEntry e) async {
    await _store([
      for (final x in await future)
        if (x.id != e.id) x,
    ]);
    await _deleteFiles(e);
    await _deleteShared();
  }

  Future<void> clear() async {
    final list = await future;
    await _store(const []);
    for (final e in list) {
      await _deleteFiles(e);
    }
    await _deleteShared();
  }

  /// The copy handed to the share sheet, which may be of a deleted file.
  Future<void> _deleteShared() async {
    final temp = await ref.read(mediaProvider).temp();
    try {
      await Directory('${temp.path}/share').delete(recursive: true);
    } on FileSystemException {
      // Nothing was shared.
    }
  }

  Future<ProcessedResult?> open(HistoryEntry e) async {
    try {
      final bytes = await File(e.path).readAsBytes();
      final thumb = File(e.thumbPath);
      final dot = e.fileName.lastIndexOf('.');
      return ProcessedResult(
        id: e.id,
        bytes: bytes,
        preset: e.preset,
        fileName: dot > 0 ? e.fileName.substring(0, dot) : e.fileName,
        width: e.width,
        height: e.height,
        pages: e.preset.isPdf && thumb.existsSync()
            ? [await thumb.readAsBytes()]
            : const [],
        pageCount: e.pages,
      );
    } on FileSystemException {
      return null;
    }
  }

  Future<void> _store(List<HistoryEntry> next) async {
    state = AsyncData(next);
    await ref.read(prefsProvider).setStringList(_key, [
      for (final e in next) jsonEncode(e.toJson()),
    ]);
  }

  Future<void> _deleteFiles(HistoryEntry e) async {
    for (final p in {e.path, e.thumbPath}) {
      try {
        await File(p).delete();
      } on FileSystemException {
        // Already gone.
      }
    }
  }
}
