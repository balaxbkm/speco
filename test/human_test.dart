import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:speco/features/editor/data/image_processor_service.dart';

import 'support/harness.dart';

/// Fails when told to, like a phone that ran out of memory.
class _Flaky extends ImageProcessorService {
  bool broken = false;
  @override
  Future<EncodedImage> process(EncodeRequest r) =>
      broken ? Future.error('out of memory') : super.process(r);
}

({Uint8List rgba, int width, int height}) _page(int shade) => (
  rgba: Uint8List.fromList([
    for (var i = 0; i < 60 * 84; i++) ...[shade, shade, shade, 255],
  ]),
  width: 60,
  height: 84,
);

bool _enabled(WidgetTester t, String label) =>
    t
        .widget<ButtonStyleButton>(
          find.ancestor(
            of: find.text(label),
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
          ),
        )
        .onPressed !=
    null;

void main() {
  testWidgets('a: every editor control', (tester) async {
    final h = Harness(tester);
    await h.start();
    h.media.next = await h.portrait();
    await h.tapText('IBPS / SBI');
    await h.tap(find.text('200×230 px').first);
    await h.tapText('Gallery');
    await h.waitFor(find.text('Portal Ready'));

    // Drag and pinch the photo.
    final stage = tester.getCenter(
      find.bySemanticsLabel('Zoom and straighten').first,
    );
    await tester.dragFrom(stage, const Offset(30, 20));
    await h.waitFor(find.text('Portal Ready'));
    final a = await tester.startGesture(stage - const Offset(20, 0));
    final b = await tester.startGesture(stage + const Offset(20, 0));
    for (var i = 0; i < 5; i++) {
      await a.moveBy(const Offset(-8, 0));
      await b.moveBy(const Offset(8, 0));
    }
    await a.up();
    await b.up();
    await h.tap(find.byTooltip('Zoom and straighten'));
    expect(find.text('1.0×'), findsNothing, reason: 'pinch zooms');
    await tester.drag(find.byType(Slider).last, const Offset(60, 0));
    await h.waitFor(find.text('Portal Ready'));
    expect(find.text('0.0°'), findsNothing);
    await h.shot('hu-adjust');
    await h.tap(find.byTooltip('Rotate 90 degrees'));
    await h.waitFor(find.text('Portal Ready'));

    for (final t in ['Smaller file', 'Smaller file', 'Larger file']) {
      await h.tap(find.byTooltip(t));
      await h.waitFor(find.text('Portal Ready'));
    }

    // Name strip.
    await h.tapText('Name and date strip');
    await h.waitFor(find.text('Portal Ready'));
    await tester.enterText(find.byType(TextField).first, 'BALA KUMAR');
    await tester.enterText(find.byType(TextField).last, '01-12-2026');
    await h.waitFor(find.text('Portal Ready'));
    await h.shot('hu-strip');
    await tester.enterText(
      find.byType(TextField).first,
      'WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW',
    );
    await h.waitFor(find.textContaining('too long for the strip'));
    expect(_enabled(tester, 'Create file'), isFalse);
    await h.shot('hu-strip-long');

    await h.tapText('Reset');
    await h.waitFor(find.text('Portal Ready'));
    expect(find.text('1.0×'), findsOneWidget);
    expect(_enabled(tester, 'Reset'), isFalse);

    // Leaving after a change asks first.
    await h.top();
    await h.tap(find.byTooltip('Rotate 90 degrees'));
    await h.back();
    expect(find.text('Discard this edit?'), findsOneWidget);
    await h.shot('hu-discard');
    await h.tapText('Keep editing');
    expect(find.text('Create file'), findsOneWidget);
    await h.back();
    await h.tapText('Discard');
    expect(find.text('Exam presets'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('b: signature controls', (tester) async {
    final h = Harness(tester);
    await h.start();
    h.media.next = await h.signature();
    await h.tapText('IBPS / SBI');
    await h.tap(find.text('140×60 px').first);
    await h.tapText('Gallery');
    await h.waitFor(find.text('Portal Ready'));
    await tester.drag(find.byType(Slider), const Offset(80, 0));
    await h.waitFor(find.text('Portal Ready'));
    final stage = tester.getCenter(
      find.bySemanticsLabel('Zoom and straighten').first,
    );
    final hold = await tester.startGesture(stage);
    await h.settle();
    await h.shot('hu-sig-original');
    await hold.up();
    await h.settle();
    await h.shot('hu-sig-clean');
    await tester.tap(find.byType(Switch));
    await h.waitFor(find.text('Portal Ready'));
    expect(find.byType(Slider), findsNothing);
    await h.tapText('Create file');
    await h.waitFor(find.text('Ready to upload'));
    await h.tapText('Save');
    final out = img.decodeJpg(h.media.files['IBPS_Signature_140x60.jpg']!)!;
    expect((out.width, out.height), (140, 60));
    expect(tester.takeException(), isNull);
  });

  testWidgets('c: rename like a person types', (tester) async {
    final h = Harness(tester);
    await h.start();
    await h.makePhoto();
    await h.tapText('Save');
    await h.tapText('IBPS_Photo_200x230.jpg');
    await h.shot('hu-rename');
    await tester.enterText(find.byType(TextField), 'My photo.JPG');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await h.settle();
    expect(find.byType(TextField), findsNothing, reason: 'Done saves');
    expect(find.text('My_photo.jpg'), findsOneWidget);
    await h.tapText('Save');
    expect(h.media.saved.keys, contains('My_photo.jpg'));
    await h.tapText('My_photo.jpg');
    await tester.enterText(find.byType(TextField), '   ');
    await h.tapText('Save');
    expect(find.text('My_photo.jpg'), findsOneWidget);

    await h.tapText('Done');
    await h.top();
    await h.tap(find.byTooltip('Settings'));
    await h.tapText('Export history');
    expect(find.text('My_photo.jpg'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('c2: Done on an unsaved file asks first', (tester) async {
    final h = Harness(tester);
    await h.start();
    await h.makePhoto();
    await h.tapText('Done');
    expect(find.text('Leave without saving?'), findsOneWidget);
    await h.tapText('Stay');
    expect(find.text('Ready to upload'), findsOneWidget);
    await h.tapText('Done');
    await h.tapText('Leave');
    expect(find.text('Quick tools'), findsOneWidget);
  });

  testWidgets('d: PDF pages, rotate, preview, other size', (tester) async {
    final h = Harness(tester);
    await h.start();
    h.media
      ..many = [Uint8List(5000)]
      ..pdf = [_page(250), _page(200), _page(150)];
    await h.tapText('Merge to PDF');
    await h.tapText('Add pages');
    await h.tapText('PDF files');
    await h.waitFor(find.text('Portal Ready'));
    expect(find.text('Create PDF, 3 pages'), findsOneWidget);
    await h.tap(find.byTooltip('Rotate page 1'));
    await h.waitFor(find.text('Portal Ready'));

    // Hold and drag page 1 onto page 3.
    final from = tester.getCenter(find.bySemanticsLabel('Page 1'));
    final to = tester.getCenter(find.bySemanticsLabel('Page 3'));
    final g = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 700));
    await g.moveTo(to);
    await tester.pump();
    await g.up();
    await h.settle(20);
    await h.waitFor(find.text('Portal Ready'));

    await h.tapText('Preview');
    expect(find.text('1 / 3'), findsOneWidget);
    await h.tap(find.byTooltip('Next page'));
    expect(find.text('2 / 3'), findsOneWidget);
    await h.shot('hu-preview');
    await h.tap(find.byTooltip('Close'));

    await h.tapText('Other');
    await tester.enterText(find.byType(TextField), '1');
    await h.settle(2);
    expect(_enabled(tester, 'Apply'), isFalse);
    await tester.enterText(find.byType(TextField), '150');
    await h.settle(2);
    await h.shot('hu-other');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await h.settle();
    expect(find.byType(TextField), findsNothing, reason: 'Done applies');
    await h.waitFor(find.text('Portal Ready'));
    await h.tapText('Create PDF, 3 pages');
    await h.waitFor(find.text('Ready to upload'));
    expect(find.textContaining('5.0 KB to'), findsOneWidget);
    expect(find.textContaining('edited limits'), findsNothing);
    await h.shot('hu-pdf-result');
    await h.tapText('Share');
    expect(h.media.shared, ['Merged.pdf']);

    // Back keeps the pages. Leaving a finished job does not ask.
    await h.back();
    expect(find.text('Create PDF, 3 pages'), findsOneWidget);
    await h.back();
    expect(find.text('Quick tools'), findsOneWidget);

    // Opened again from history, it still knows its pages.
    await h.top();
    await h.tap(find.byTooltip('Settings'));
    await h.tapText('Export history');
    await h.tapText('Merged.pdf');
    expect(find.text('3 pages'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('e: leaving a PDF asks before losing pages', (tester) async {
    final h = Harness(tester);
    await h.start();
    h.media.many = [await h.certificate()];
    await h.tapText('Merge to PDF');
    await h.tapText('Add pages');
    await h.tapText('Photos or scans');
    await h.waitFor(find.text('Portal Ready'));
    await h.back();
    expect(find.text('Keep editing'), findsOneWidget);
    await h.tapText('Keep editing');
    expect(find.text('Create PDF, 1 page'), findsOneWidget);
    await h.tap(find.byTooltip('Back'));
    await h.tapText('Discard');
    expect(find.text('Quick tools'), findsOneWidget);
  });

  testWidgets('f: slow pages do not land in the next PDF', (tester) async {
    final h = Harness(tester);
    await h.start();
    final gate = Completer<void>();
    h.media
      ..many = [Uint8List(5000)]
      ..pdf = [_page(250)]
      ..gate = gate;
    await h.tapText('Merge to PDF');
    await h.tapText('Add pages');
    await h.tapText('PDF files');
    await h.back();
    if (find.text('Discard').evaluate().isNotEmpty) await h.tapText('Discard');
    await h.tapText('Merge to PDF');
    gate.complete();
    await h.settle(20);
    expect(find.text('Add photos, scans or PDFs to start'), findsOneWidget);
    expect(find.text('Create PDF'), findsOneWidget);
    expect(find.text('Add pages'), findsOneWidget);
  });

  testWidgets('g2: a bad PDF is explained and keeps the finished one', (
    tester,
  ) async {
    final h = Harness(tester);
    await h.start();
    await h.tapText('Merge to PDF');
    h.media.many = [await h.portrait()];
    await h.tapText('Add pages');
    await h.tapText('Photos or scans');
    await h.waitFor(find.text('Portal Ready'));
    h.media.many = [Uint8List.fromList('%PDF-1.4 broken'.codeUnits)];
    await h.tapText('Add pages');
    await h.tapText('PDF files');
    expect(find.textContaining("Can't open this PDF"), findsOneWidget);
    // Nothing was added, so there is nothing to work out again.
    expect(find.text('Working'), findsNothing);
    expect(_enabled(tester, 'Create PDF, 1 page'), isTrue);
  });

  testWidgets('g: a failure never offers the old file', (tester) async {
    final h = Harness(tester);
    final p = _Flaky();
    await h.start(processor: p);
    h.media.next = await h.portrait();
    await h.tapText('IBPS / SBI');
    await h.tap(find.text('200×230 px').first);
    await h.tapText('Gallery');
    await h.waitFor(find.text('Portal Ready'));
    p.broken = true;
    await h.tap(find.byTooltip('Rotate 90 degrees'));
    await h.waitFor(find.textContaining('Something went wrong'));
    expect(_enabled(tester, 'Create file'), isFalse);
    await h.shot('hu-failed');
    p.broken = false;
    await h.tap(find.byTooltip('Rotate 90 degrees'));
    await h.waitFor(find.text('Portal Ready'));
    expect(_enabled(tester, 'Create file'), isTrue);
  });

  testWidgets('h: search, filters and new preset from search', (tester) async {
    final h = Harness(tester);
    await h.start();
    await h.tapText('Search SSC, UPSC, IBPS...');
    await tester.enterText(find.byType(TextField), 'tnpsc');
    await h.settle(3);
    expect(find.textContaining('TNPSC'), findsWidgets);
    expect(find.text('200×230 px'), findsNothing);
    for (final f in ['Photo', 'Signature', 'PDF', 'Mine', 'All']) {
      await h.tap(find.text(f).first);
    }
    await h.tap(find.byTooltip('Clear search'));
    expect(find.text('200×230 px'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'KPSC group 4');
    await h.settle(3);
    expect(find.text('No preset for "KPSC group 4"'), findsOneWidget);
    await h.shot('hu-noresults');
    await h.tapText('Create preset');
    expect(find.text('KPSC group 4'), findsOneWidget);
    await h.tapText('Save');
    expect(find.text('Enter a value.'), findsOneWidget);
    await h.shot('hu-preset-empty');
    for (final (i, v) in ['3.5', '4.5', '20', '50'].indexed) {
      if (i == 0) await h.tapText('cm');
      await tester.enterText(find.byType(TextField).at(i + 1), v);
    }
    await h.settle(3);
    expect(find.text('= 276×354 px at 200 DPI'), findsOneWidget);
    await h.shot('hu-preset-cm');
    await tester.enterText(find.byType(TextField).last, '900');
    await h.settle(3);
    expect(find.text('Use a DPI between 50 and 600.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '300');
    await h.settle(3);
    expect(find.text('= 413×531 px at 300 DPI'), findsOneWidget);
    await h.tapText('Save');
    expect(find.text('KPSC group 4'), findsWidgets);
    expect(find.text('413×531 px'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('i: my presets, edit, copy, delete, undo, PNG', (tester) async {
    final h = Harness(tester);
    await h.start();
    // Change an exam's limits and keep them.
    await h.tapText('IBPS / SBI');
    await h.tap(find.text('200×230 px').first);
    await h.tapText('Change these limits');
    await tester.enterText(find.byType(TextField).last, '80');
    await h.settle(3);
    await h.tapText('Save as my preset');
    await h.shot('hu-save-as');
    await h.tapText('PNG');
    await h.tapText('Save');
    await h.back();
    await h.top();
    await h.tap(find.byTooltip('Settings'));
    await h.tapText('My presets');
    expect(find.text('IBPS photo'), findsOneWidget);
    Future<void> menu(String s) async {
      await h.tap(find.byType(PopupMenuButton<int>).first);
      await h.tapText(s);
    }

    await menu('Duplicate');
    expect(find.text('IBPS photo copy'), findsOneWidget);
    await menu('Edit');
    await tester.enterText(find.byType(TextField).first, 'Bank photo');
    await h.tapText('Save');
    expect(find.text('Bank photo'), findsOneWidget);
    await menu('Delete');
    expect(find.text('Bank photo'), findsNothing);
    await h.tapText('Undo');
    expect(find.text('Bank photo'), findsOneWidget);
    await h.shot('hu-mypresets');
    await h.tapText('Bank photo');
    h.media.next = await h.portrait();
    await h.tapText('Gallery');
    await h.waitFor(find.text('Portal Ready'));
    await h.tapText('Create file');
    await h.waitFor(find.text('Ready to upload'));
    await h.tapText('Save');
    final (name, bytes) = (
      h.media.files.keys.single,
      h.media.files.values.single,
    );
    expect(name, 'Bank_photo_200x230.png');
    expect(img.decodePng(bytes)!.width, 200);
    expect(tester.takeException(), isNull);
  });

  testWidgets('j: settings, theme, language, restore, licences', (
    tester,
  ) async {
    final h = Harness(tester);
    await h.start();
    await h.tapText('Your files stay on this phone');
    await h.shot('hu-privacy-sheet');
    await h.tapText('Read the privacy policy');
    await h.waitFor(find.text('Your files'));
    await h.back();
    await h.top();
    await h.tap(find.byTooltip('Settings'));
    await h.tapText('Theme');
    await h.tapText('Dark');
    expect(
      Theme.of(tester.element(find.text('Theme'))).brightness,
      Brightness.dark,
    );
    await h.shot('hu-dark-settings');
    await h.tapText('Language');
    await h.tapText('Hindi');
    await h.shot('hu-language');
    await h.tap(find.text('English').last);
    await h.tapText('Restore Purchases');
    expect(find.textContaining('Checking'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await h.settle();
    expect(find.textContaining('No purchase found'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await h.settle();
    await h.tapText('Open-source licences');
    await h.settle(20);
    expect(find.byType(LicensePage), findsOneWidget);
    await h.shot('hu-licences');
    expect(tester.takeException(), isNull);
  });

  testWidgets('k: history open, share, missing file, add to PDF', (
    tester,
  ) async {
    final h = Harness(tester);
    await h.start();
    await h.makePhoto();
    await tester.drag(
      find.bySemanticsLabel('Compare before and after'),
      const Offset(60, 0),
    );
    await h.tapText('Save');
    await h.tapText('Add to PDF');
    await h.waitFor(find.text('Create PDF, 1 page'));
    await h.waitFor(find.text('Portal Ready'));
    await h.back();
    if (find.text('Discard').evaluate().isNotEmpty) await h.tapText('Discard');
    expect(find.text('Ready to upload'), findsOneWidget);
    await h.tapText('Done');
    await h.top();
    await h.tap(find.byTooltip('Settings'));
    await h.tapText('Export history');
    await h.tap(find.byType(PopupMenuButton<int>));
    await h.tapText('Share');
    expect(h.media.shared, ['IBPS_Photo_200x230.jpg']);
    await h.tap(find.byType(PopupMenuButton<int>));
    await h.tapText('Export again');
    expect(find.text('Ready to upload'), findsOneWidget);
    await h.shot('hu-history-open');
    await h.back();
    for (final f in h.media.root.listSync(recursive: true)) {
      if (f.path.endsWith('.jpg')) f.deleteSync();
    }
    await h.tapText('IBPS_Photo_200x230.jpg');
    expect(find.textContaining('no longer in history'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('k2: closed behind the camera, the job continues', (
    tester,
  ) async {
    final h = Harness(tester);
    await h.start();
    h.media.stuck = true;
    await h.tapText('IBPS / SBI');
    await h.tap(find.text('140×60 px').first);
    await h.tapText('Camera');
    final kept = {for (final k in h.prefs.getKeys()) k: h.prefs.get(k)!};
    await tester.pumpWidget(const SizedBox());

    final again = Harness(tester);
    await again.start(saved: kept, lost: await h.signature());
    await again.waitFor(find.text('Portal Ready'));
    expect(find.text('IBPS signature'), findsOneWidget);
    expect(find.text('140×60 px, locked'), findsOneWidget);
    expect(again.prefs.getKeys().where((k) => k.contains('pending')), isEmpty);
  });

  testWidgets('l: sideways phone', (tester) async {
    final h = Harness(tester);
    await h.start(size: const Size(800, 360));
    await h.shot('hu-land-home');
    await h.makePhoto();
    await h.shot('hu-land-result');
    await h.back();
    await h.shot('hu-land-editor');
    expect(tester.takeException(), isNull);
  });

  for (final (label, sizes) in [
    ('SSC', ['276×354 px', '472×157 px']),
    ('UPSC', ['600×600 px']),
    ('IBPS / SBI', ['140×60 px', '240×240 px', '800×400 px']),
    ('NEET / JEE', ['276×354 px', '800×1200 px', '472×157 px']),
  ]) {
    testWidgets('m: $label files have the exact size', (tester) async {
      final h = Harness(tester);
      await h.start();
      for (final size in sizes) {
        final [w, t] = size
            .replaceAll(' px', '')
            .split('×')
            .map(int.parse)
            .toList();
        h.media.next = w > t * 1.5 ? await h.signature() : await h.portrait();
        h.media.files.clear();
        await h.top();
        await h.tapText('Search SSC, UPSC, IBPS...');
        await tester.enterText(
          find.byType(TextField),
          label.split(' / ').first,
        );
        await h.settle(3);
        await h.tap(find.text(size).first);
        await h.tapText('Gallery');
        await h.waitFor(find.text('Portal Ready'));
        await h.tapText('Create file');
        await h.waitFor(find.text('Ready to upload'));
        await h.tapText('Save');
        final out = img.decodeJpg(h.media.files.values.single)!;
        expect((out.width, out.height), (w, t));
        await h.tapText('Done');
      }
      expect(tester.takeException(), isNull);
    });
  }
}
