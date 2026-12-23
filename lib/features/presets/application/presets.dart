import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/storage/prefs.dart';
import '../../monetization/application/monetization_service.dart';
import '../domain/exam_preset.dart';

final examsProvider = FutureProvider<List<Exam>>((ref) async {
  final text = await rootBundle.loadString('assets/data/exam_presets.json');
  return parseExams(jsonDecode(text) as Map<String, dynamic>);
});

final customPresetsProvider = NotifierProvider<CustomPresets, List<ExamPreset>>(
  CustomPresets.new,
);

/// Presets made by the user, stored on the phone.
class CustomPresets extends Notifier<List<ExamPreset>> {
  static const _key = 'presets.custom';

  @override
  List<ExamPreset> build() {
    final saved = ref.watch(prefsProvider).getStringList(_key) ?? const [];
    final out = <ExamPreset>[];
    for (final s in saved) {
      try {
        out.add(
          ExamPreset.fromJson(
            jsonDecode(s) as Map<String, dynamic>,
            isCustom: true,
          ),
        );
      } catch (_) {
        // Skip one damaged entry instead of losing the whole list.
      }
    }
    return out;
  }

  bool get canAdd =>
      ref.read(monetizationProvider).isPro ||
      state.length < AdConfig.freePresetLimit;

  String newId() => 'custom-${DateTime.now().microsecondsSinceEpoch}';

  /// Adds or replaces. Returns false at the free limit. Existing presets can
  /// always be edited.
  bool save(ExamPreset p, {int? at}) {
    final i = state.indexWhere((e) => e.id == p.id);
    if (i < 0 && !canAdd) return false;
    final next = [...state];
    if (i >= 0) {
      next[i] = p;
    } else {
      next.insert((at ?? next.length).clamp(0, next.length), p);
    }
    _store(next);
    return true;
  }

  int remove(String id) {
    final i = state.indexWhere((e) => e.id == id);
    if (i >= 0) _store([...state]..removeAt(i));
    return i;
  }

  void _store(List<ExamPreset> next) {
    state = next;
    ref.read(prefsProvider).setStringList(_key, [
      for (final p in next) jsonEncode(p.toJson()),
    ]);
  }
}
