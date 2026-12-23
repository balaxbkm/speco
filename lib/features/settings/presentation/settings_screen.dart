import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/speco_icons.dart';
import '../../../core/theme/speco_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/components.dart';
import '../../monetization/application/monetization_service.dart';
import '../../monetization/presentation/pro_sheet.dart';
import '../../presets/application/presets.dart';
import '../application/theme_mode.dart';

const appVersion = '1.0.0';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    // The store can take a few seconds to answer.
    showNote(context, l.checkingStore);
    final r = await ref.read(monetizationProvider.notifier).restore();
    if (!context.mounted) return;
    showNote(context, switch (r) {
      RestoreOutcome.restored => l.restored,
      RestoreOutcome.nothing => l.notRestored,
      RestoreOutcome.storeUnavailable => l.storeDown,
    });
  }

  Future<T?> _choose<T>(
    BuildContext context,
    String title,
    List<(T?, String, String?)> options,
    T selected,
  ) => showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: SpecoText.section),
            const SizedBox(height: 12),
            for (final (value, label, note) in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Semantics(
                  selected: value == selected,
                  child: RowCard(
                    title: label,
                    value: note,
                    trailing: value == selected
                        ? Icon(SpecoIcons.check, color: context.colors.primary)
                        : const SizedBox(),
                    onTap: value == null
                        ? null
                        : () => Navigator.pop(context, value),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final mode = ref.watch(themeModeProvider);
    final names = {
      ThemeMode.system: l.themeSystem,
      ThemeMode.light: l.themeLight,
      ThemeMode.dark: l.themeDark,
    };
    final rows = [
      RowCard(title: l.restore, onTap: () => _restore(context, ref)),
      RowCard(
        title: l.myPresets,
        value: '${ref.watch(customPresetsProvider).length}',
        onTap: () => context.push('/my-presets'),
      ),
      RowCard(title: l.history, onTap: () => context.push('/history')),
      RowCard(
        title: l.theme,
        value: names[mode],
        onTap: () async {
          final m = await _choose(context, l.theme, [
            for (final e in names.entries) (e.key, e.value, null),
          ], mode);
          if (m != null) ref.read(themeModeProvider.notifier).set(m);
        },
      ),
      RowCard(
        title: l.language,
        value: l.english,
        onTap: () => _choose<String>(context, l.language, [
          ('en', l.english, null),
          (null, l.hindi, l.comingSoon),
          (null, l.tamil, l.comingSoon),
        ], 'en'),
      ),
      RowCard(title: l.privacyPolicy, onTap: () => context.push('/privacy')),
      if (ref.watch(monetizationProvider).privacyOptions)
        RowCard(
          title: l.adPrivacy,
          onTap: () =>
              ref.read(monetizationProvider.notifier).showPrivacyOptions(),
        ),
      RowCard(title: l.aboutSpecs, onTap: () => context.push('/about')),
      RowCard(
        title: l.licenses,
        onTap: () => showLicensePage(
          context: context,
          applicationName: l.appName,
          applicationVersion: appVersion,
        ),
      ),
    ];
    return SpecoScaffold(
      title: l.settings,
      children: [
        const ProCard(),
        const SizedBox(height: 10),
        for (final r in rows)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: r),
        const SizedBox(height: 8),
        Text(
          l.version(appVersion),
          style: SpecoText.small.copyWith(color: context.colors.inkMuted),
        ),
      ],
    );
  }
}

class AboutSpecsScreen extends StatelessWidget {
  const AboutSpecsScreen({super.key});
  @override
  Widget build(BuildContext context) => SpecoScaffold(
    title: context.l10n.aboutSpecs,
    children: [
      Text(context.l10n.disclaimer, style: SpecoText.card),
      const SizedBox(height: 16),
      Text(context.l10n.aboutSpecsBody, style: SpecoText.body),
    ],
  );
}

final _policy = FutureProvider(
  (ref) => rootBundle.loadString('assets/data/privacy_policy.md'),
);

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => SpecoScaffold(
    title: context.l10n.privacyPolicy,
    children: [
      for (final line in (ref.watch(_policy).value ?? '').split('\n'))
        if (line.startsWith('## '))
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 4),
            child: Semantics(
              header: true,
              child: Text(line.substring(3), style: SpecoText.section),
            ),
          )
        else if (line.startsWith('- '))
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('•  ${line.substring(2)}', style: SpecoText.body),
          )
        else if (line.isNotEmpty && !line.startsWith('# '))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(line, style: SpecoText.body),
          ),
    ],
  );
}
