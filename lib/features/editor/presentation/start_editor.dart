import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/gateways.dart';
import '../../../core/theme/speco_icons.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/components.dart';
import '../../presets/domain/exam_preset.dart';
import '../application/editor_controller.dart';
import '../data/image_source.dart';

enum PickOutcome { canceled, cameraDenied, unreadable, failed }

/// Picks an image and loads it. Returns null when the editor is ready.
Future<PickOutcome?> pickIntoEditor(
  WidgetRef ref, {
  required bool camera,
  ExamPreset? preset,
  DocumentKind kind = DocumentKind.photo,
}) async {
  // Read first: the sheet that asked may close while the camera is open.
  final media = ref.read(mediaProvider);
  final editor = ref.read(editorProvider.notifier);
  try {
    final bytes = await media.pickImage(camera: camera);
    if (bytes == null) return PickOutcome.canceled;
    await editor.open(bytes, preset: preset, kind: kind);
    return null;
  } on UnreadableImage {
    return PickOutcome.unreadable;
  } on MediaException catch (e) {
    return e.reason == MediaFailure.cameraDenied
        ? PickOutcome.cameraDenied
        : PickOutcome.failed;
  } catch (_) {
    return PickOutcome.failed;
  }
}

String pickMessage(BuildContext context, PickOutcome o) => switch (o) {
  PickOutcome.cameraDenied => context.l10n.cameraDenied,
  PickOutcome.unreadable =>
    '${context.l10n.cantOpen}. ${context.l10n.cantOpenBody}',
  _ => context.l10n.somethingWrong,
};

/// Quick tools: choose camera or gallery first, then a preset in the editor.
Future<void> startQuickTool(
  BuildContext context,
  WidgetRef ref,
  DocumentKind kind,
) async {
  final camera = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RowCard(
              title: context.l10n.gallery,
              leading: const Icon(SpecoIcons.image),
              onTap: () => Navigator.pop(context, false),
            ),
            const SizedBox(height: 8),
            RowCard(
              title: context.l10n.camera,
              leading: const Icon(SpecoIcons.photoCamera),
              onTap: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    ),
  );
  if (camera == null || !context.mounted) return;
  final outcome = await pickIntoEditor(ref, camera: camera, kind: kind);
  if (!context.mounted || outcome == PickOutcome.canceled) return;
  outcome == null
      ? context.push('/editor')
      : showNote(context, pickMessage(context, outcome));
}
