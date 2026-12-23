import '../../presets/domain/exam_preset.dart';

class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.fileName,
    required this.title,
    required this.preset,
    required this.bytes,
    required this.width,
    required this.height,
    required this.time,
    this.pages = 0,
    this.path = '',
    this.thumbPath = '',
  });
  final String id, fileName, title, path, thumbPath;
  final ExamPreset preset;
  final int bytes, width, height, pages;
  final DateTime time;

  Map<String, dynamic> toJson() => {
    'id': id,
    'fileName': fileName,
    'title': title,
    'preset': preset.toJson(),
    'isCustom': preset.isCustom,
    'examId': preset.examId,
    'examName': preset.examName,
    'bytes': bytes,
    'width': width,
    'height': height,
    'pages': pages,
    'time': time.millisecondsSinceEpoch,
  };

  /// iOS moves the app folder between updates, so paths are never stored.
  factory HistoryEntry.fromJson(Map<String, dynamic> j, String folder) {
    final preset = ExamPreset.fromJson(
      j['preset'] as Map<String, dynamic>,
      examId: j['examId'] as String,
      examName: j['examName'] as String,
      isCustom: j['isCustom'] as bool,
    );
    final id = j['id'] as String;
    final path = '$folder/$id.${preset.format.extension}';
    return HistoryEntry(
      id: id,
      fileName: j['fileName'] as String,
      title: j['title'] as String,
      preset: preset,
      bytes: j['bytes'] as int,
      width: j['width'] as int,
      height: j['height'] as int,
      pages: j['pages'] as int? ?? 0,
      time: DateTime.fromMillisecondsSinceEpoch(j['time'] as int),
      path: path,
      thumbPath: preset.isPdf ? '$folder/$id.thumb.jpg' : path,
    );
  }
}
