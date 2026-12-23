import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/gateways.dart';
import '../../../core/theme/speco_icons.dart';
import '../../../core/theme/speco_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/components.dart';
import '../../editor/application/editor_controller.dart';
import '../../editor/presentation/start_editor.dart';
import '../../history/application/history.dart';
import '../../history/presentation/history_screen.dart';
import '../../monetization/application/monetization_service.dart';
import '../../monetization/presentation/ad_slot.dart';
import '../../monetization/presentation/pro_sheet.dart';
import '../../pdf_merger/application/merge_controller.dart';
import '../../presets/application/presets.dart';
import '../../presets/domain/exam_preset.dart';
import '../../presets/presentation/preset_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterFirstFrame());
  }

  Future<void> _afterFirstFrame() async {
    ref.read(monetizationProvider.notifier).startAds();
    try {
      final lost = await ref.read(mediaProvider).recoverLostImage();
      if (lost == null || !mounted) return;
      await ref.read(editorProvider.notifier).open(lost);
      if (mounted) context.push('/editor');
    } catch (_) {
      // Nothing to recover.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, c = context.colors;
    final exams = ref.watch(examsProvider).value ?? const <Exam>[];
    final recent = (ref.watch(historyProvider).value ?? const []).take(3);
    final isPro = ref.watch(monetizationProvider.select((m) => m.isPro));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.tagline,
                                  style: SpecoText.small.copyWith(
                                    color: c.inkMuted,
                                  ),
                                ),
                                Semantics(
                                  header: true,
                                  child: Text(
                                    l.appName,
                                    style: SpecoText.headline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CircleAction(
                            icon: SpecoIcons.settings,
                            label: l.settings,
                            onTap: () => context.push('/settings'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _SearchButton(
                        onTap: () => context.push('/presets?focus=1'),
                      ),
                      const SizedBox(height: 12),
                      HeroCard(
                        icon: SpecoIcons.verifiedUserFill,
                        eyebrow: l.privacyEyebrow,
                        title: l.privacyTitle,
                        body: l.privacyBody,
                        onTap: () => _showPrivacy(context),
                      ),
                      const SizedBox(height: 8),
                      SectionTitle(l.quickTools),
                      _QuickTools([
                        (
                          SpecoIcons.aspectRatio,
                          l.resizePhoto,
                          () =>
                              startQuickTool(context, ref, DocumentKind.photo),
                        ),
                        (
                          SpecoIcons.signature,
                          l.cleanSignatureTool,
                          () => startQuickTool(
                            context,
                            ref,
                            DocumentKind.signature,
                          ),
                        ),
                        (
                          SpecoIcons.pictureAsPdf,
                          l.mergePdf,
                          () {
                            ref.read(mergeProvider.notifier).start();
                            context.push('/merge');
                          },
                        ),
                        (
                          SpecoIcons.tune,
                          l.customSize,
                          () => showPresetSheet(context, customSizePreset),
                        ),
                      ]),
                      const SizedBox(height: 8),
                      SectionTitle(
                        l.popularExams,
                        action: l.seeAll,
                        onAction: () => context.push('/presets'),
                      ),
                      for (final e in exams.take(4))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: RowCard(
                            title: e.name,
                            subtitle: e.note,
                            onTap: () => context.push('/presets?exam=${e.id}'),
                          ),
                        ),
                      if (recent.isNotEmpty) ...[
                        SectionTitle(
                          l.recentExports,
                          action: l.seeAll,
                          onAction: () => context.push('/history'),
                        ),
                        for (final e in recent)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: HistoryCard(
                              e,
                              onTap: () => openHistory(context, ref, e),
                            ),
                          ),
                      ],
                      if (!isPro) ...[
                        const SizedBox(height: 8),
                        RowCard(
                          ink: true,
                          title: l.removeAdsForever,
                          subtitle: l.onePayment,
                          leading: const Icon(SpecoIcons.diamond),
                          onTap: () => showProSheet(context),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const AdSlot(),
          ],
        ),
      ),
    );
  }
}

void _showPrivacy(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (sheet) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(sheet.l10n.privacyTitle, style: SpecoText.headline),
        const SizedBox(height: 8),
        Text(sheet.l10n.privacyDetail, style: SpecoText.body),
        const SizedBox(height: 12),
        InfoLine(sheet.l10n.privacyAds),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () {
            Navigator.pop(sheet);
            context.push('/privacy');
          },
          child: Text(sheet.l10n.readPolicy),
        ),
      ],
    ),
  ),
);

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SpecoCard(
    onTap: onTap,
    radius: Corner.field,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(
      children: [
        Icon(SpecoIcons.search, size: 22, color: context.colors.inkMuted),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            context.l10n.searchHint,
            style: SpecoText.body.copyWith(color: context.colors.inkMuted),
          ),
        ),
      ],
    ),
  );
}

class _QuickTools extends StatelessWidget {
  const _QuickTools(this.tools);
  final List<(IconData, String, VoidCallback)> tools;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final large = MediaQuery.textScalerOf(context).scale(13) > 17;
      final columns = box.maxWidth < 310 || large ? 2 : 4;
      return Wrap(
        runSpacing: 8,
        children: [
          for (final (icon, label, onTap) in tools)
            SizedBox(
              width: box.maxWidth / columns,
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(Corner.card),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 4,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: context.colors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            icon,
                            color: context.colors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.textScalerOf(context)
                                .scale(76),
                          ),
                          child: Text(
                            label,
                            style: SpecoText.label,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
