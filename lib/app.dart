import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/speco_theme.dart';
import 'features/editor/application/editor_controller.dart';
import 'features/editor/presentation/editor_screen.dart';
import 'features/export/application/export_controller.dart';
import 'features/export/presentation/result_screen.dart';
import 'features/history/presentation/history_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/pdf_merger/presentation/merge_screen.dart';
import 'features/presets/domain/exam_preset.dart';
import 'features/presets/presentation/my_presets_screen.dart';
import 'features/presets/presentation/preset_list_screen.dart';
import 'features/settings/application/theme_mode.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'l10n/app_localizations.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'presets',
            builder: (_, s) => PresetListScreen(
              examId: s.uri.queryParameters['exam'],
              focus: s.uri.queryParameters['focus'] == '1',
            ),
          ),
          GoRoute(
            path: 'editor',
            redirect: (_, _) => ref.read(editorProvider) == null ? '/' : null,
            builder: (_, _) => const EditorScreen(),
          ),
          GoRoute(
            path: 'result',
            redirect: (_, _) => ref.read(resultProvider) == null ? '/' : null,
            builder: (_, s) => ResultScreen(
              origin:
                  ResultOrigin.values
                      .asNameMap()[s.uri.queryParameters['from']] ??
                  ResultOrigin.history,
            ),
          ),
          GoRoute(
            path: 'merge',
            builder: (_, _) => const MergeScreen(),
            routes: [
              GoRoute(
                path: 'preview',
                builder: (_, _) => const PdfPreviewScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'my-presets',
            builder: (_, _) => const MyPresetsScreen(),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (_, s) {
                  final e = s.extra as ({ExamPreset preset, bool isNew})?;
                  final name = s.uri.queryParameters['name'];
                  return PresetFormScreen(
                    from: e?.preset,
                    isNew: e?.isNew ?? true,
                    name: name == null || name.isEmpty ? null : name,
                  );
                },
              ),
            ],
          ),
          GoRoute(path: 'history', builder: (_, _) => const HistoryScreen()),
          GoRoute(path: 'settings', builder: (_, _) => const SettingsScreen()),
          GoRoute(path: 'privacy', builder: (_, _) => const PrivacyScreen()),
          GoRoute(path: 'about', builder: (_, _) => const AboutSpecsScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class SpecoApp extends ConsumerWidget {
  const SpecoApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    onGenerateTitle: (c) => AppLocalizations.of(c).appName,
    debugShowCheckedModeBanner: false,
    theme: specoTheme(Brightness.light),
    darkTheme: specoTheme(Brightness.dark),
    themeMode: ref.watch(themeModeProvider),
    routerConfig: ref.watch(routerProvider),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
  );
}
