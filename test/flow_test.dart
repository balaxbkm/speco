import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speco/core/platform/gateways.dart';

import 'package:speco/features/monetization/data/store_gateway.dart';

import 'support/harness.dart';

void main() {
  for (final dark in [false, true]) {
    final t = dark ? 'dark' : 'light';
    testWidgets('photo: preset to saved file ($t)', (tester) async {
      final h = Harness(tester);
      await h.start(dark: dark);
      expect(find.textContaining('100%'), findsNothing);
      expect(find.text('Recent exports'), findsNothing);
      await h.shot('$t-home');

      await h.tapText('IBPS / SBI');
      await h.shot('$t-presets');
      await h.tap(find.text('200×230 px').first);
      await h.tapText('Change these limits');
      await tester.enterText(find.byType(TextField).last, '10');
      await tester.pump();
      expect(find.text('Minimum must be lower than maximum.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '60');
      await tester.pump();
      expect(find.text('Edited'), findsOneWidget);
      await h.shot('$t-limits');
      await h.tapText('Reset');
      expect(find.text('Edited'), findsNothing);

      h.media.next = await h.portrait();
      await h.tapText('Gallery');
      await h.waitFor(find.text('Portal Ready'));
      await h.shot('$t-editor');
      await h.tapText('Create file');
      await h.waitFor(find.text('Ready to upload'));
      await h.shot('$t-result');

      await h.tapText('Save');
      await h.waitFor(find.text('Saved'));
      expect(h.media.saved.keys.single, 'IBPS_Photo_200x230.jpg');
      expect(h.media.saved.values.single, inInclusiveRange(20480, 50000));
      await h.tapText('Share');
      expect(h.media.shared, ['IBPS_Photo_200x230.jpg']);
      await h.tapText('Done');
      expect(h.ads.shown, 0, reason: 'saving and sharing count as one export');
      await tester.scrollUntilVisible(
        find.text('Recent exports'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await h.settle(6);
      await h.shot('$t-home-recent');
    });

    testWidgets('signature is cleaned ($t)', (tester) async {
      final h = Harness(tester);
      await h.start(dark: dark);
      h.media.next = await h.signature();
      await h.tapText('Clean\nSignature'.replaceAll('\n', ' '));
      await h.tapText('Gallery');
      await h.waitFor(find.text('Choose preset'));
      await h.tapText('Choose preset');
      await h.tap(find.text('472×157 px').first);
      await h.waitFor(find.text('Portal Ready'));
      expect(find.text('SSC signature'), findsOneWidget);
      await h.shot('$t-signature');
    });

    testWidgets('PDF: add, reorder, remove, create ($t)', (tester) async {
      final h = Harness(tester);
      await h.start(dark: dark);
      final page = await h.certificate();
      h.media.many = [page, page, page];
      await h.tapText('Merge to PDF');
      await h.tapText('Any PDF');
      await h.tap(find.text('50–300 KB').first);
      expect(find.text('NEET certificate'), findsOneWidget);
      await h.tapText('Add pages');
      await h.tapText('Photos or scans');
      await h.waitFor(find.text('Create PDF, 3 pages'));
      await h.waitFor(find.text('Portal Ready'));
      await h.shot('$t-merge');
      await h.tap(find.byTooltip('Remove page 2'));
      expect(find.text('Create PDF, 2 pages'), findsOneWidget);
      await h.tapText('Undo');
      await h.waitFor(find.text('Portal Ready'));
      await h.tapText('Create PDF, 3 pages');
      await h.waitFor(find.text('Ready to upload'));
      await h.shot('$t-pdf-result');
      await h.tapText('Save');
      expect(
        h.media.saved['NEET_Certificate.pdf'],
        inInclusiveRange(51200, 300000),
      );
    });

    testWidgets('settings, history, presets ($t)', (tester) async {
      final h = Harness(tester);
      await h.start(dark: dark);
      await h.tap(find.byTooltip('Settings'));
      await h.shot('$t-settings');
      await h.tapText('My presets');
      await h.tapText('New preset');
      await tester.enterText(find.byType(TextField).at(0), 'MPSC photo');
      for (final (i, v) in ['200', '230', '20', '50'].indexed) {
        await tester.enterText(find.byType(TextField).at(i + 1), v);
      }
      await tester.pump();
      await h.shot('$t-new-preset');
      await h.tapText('Save');
      expect(find.text('MPSC photo'), findsOneWidget);
      expect(find.text('1 of 3 free'), findsOneWidget);
    });
  }

  testWidgets('over the limit explains the fix', (tester) async {
    final h = Harness(tester);
    await h.start();
    h.media.next = await h.portrait();
    await h.tapText('Custom Size');
    for (final (i, v) in ['3000', '3000', '0', '10'].indexed) {
      await tester.enterText(find.byType(TextField).at(i), v);
    }
    await tester.pump();
    await h.tapText('Gallery');
    await h.waitFor(find.text('Over limit'));
    await h.tapText('Create file');
    await h.waitFor(find.text('Not ready yet'));
    expect(find.textContaining("Can't reach 10 KB"), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    await h.shot('light-over');
  });

  testWidgets('camera denied, unreadable file and full storage', (
    tester,
  ) async {
    final h = Harness(tester);
    await h.start();
    h.media.fail = MediaFailure.cameraDenied;
    await h.tapText('IBPS / SBI');
    await h.tap(find.text('200×230 px').first);
    await h.tapText('Camera');
    expect(find.textContaining('Camera access is off'), findsOneWidget);
    h.media.next = Uint8List.fromList([1, 2, 3]);
    await h.tapText('Gallery');
    expect(find.textContaining("Can't open this image"), findsOneWidget);
    h.media
      ..next = await h.portrait()
      ..fail = MediaFailure.noSpace;
    await h.tapText('Gallery');
    await h.waitFor(find.text('Portal Ready'));
    await h.tapText('Create file');
    await h.waitFor(find.text('Ready to upload'));
    await h.tapText('Save');
    expect(find.textContaining('Not enough space'), findsOneWidget);
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('Pro hides the ads and the offer', (tester) async {
    final h = Harness(tester);
    await h.start(saved: {'pro.owned': true}, size: const Size(360, 1600));
    expect(find.text('Remove Ads Forever'), findsNothing);
    expect(find.text('Ad'), findsNothing);
  });

  for (final (size, text) in [
    (const Size(320, 640), 1.0),
    (const Size(360, 800), 2.0),
  ]) {
    testWidgets('fits ${size.width.toInt()}dp at ${text}x text', (
      tester,
    ) async {
      final h = Harness(tester);
      await h.start(size: size, text: text);
      final n = '${size.width.toInt()}-${text.toInt()}x';
      await h.shot('$n-home');
      h.media.next = await h.portrait();
      await h.tapText('IBPS / SBI');
      await h.shot('$n-presets');
      await h.tap(find.text('200×230 px').first);
      await h.tapText('Change these limits');
      await h.shot('$n-limits');
      await h.tapText('Gallery');
      await h.waitFor(find.text('Portal Ready'));
      await h.shot('$n-editor');
      await h.tapText('Create file');
      await h.waitFor(find.text('Ready to upload'));
      await h.shot('$n-result');
      expect(tester.takeException(), isNull);
    });
  }

  Future<void> export(Harness h, String action) async {
    await h.tapText('IBPS / SBI');
    await h.tap(find.text('200×230 px').first);
    await h.tapText('Gallery');
    await h.waitFor(find.text('Portal Ready'));
    await h.tapText('Create file');
    await h.waitFor(find.text('Ready to upload'));
    await h.tapText(action);
    await h.tapText('Done');
  }

  testWidgets('limit: full-screen ad only after the second export', (
    tester,
  ) async {
    final h = Harness(tester);
    await h.start();
    h.media.next = await h.portrait();
    await export(h, 'Share');
    expect(h.ads.shown, 0);
    await export(h, 'Share');
    expect(h.ads.shown, 1);
    await export(h, 'Share');
    expect(h.ads.shown, 1);

    // The three files are in history, and can be deleted.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    await h.settle();
    await h.tap(find.byTooltip('Settings'));
    await h.tapText('Export history');
    await h.shot('light-history');
    final options = find.byType(PopupMenuButton<int>);
    expect(options, findsNWidgets(3));
    await h.tap(options.first);
    await h.tapText('Delete');
    expect(options, findsNWidgets(2));
    await h.tapText('Clear all');
    await h.tap(find.text('Clear all').last);
    expect(options, findsNothing);
    final left = h.media.root.listSync(recursive: true).whereType<File>();
    expect(left, isEmpty, reason: 'deleting removes the private copies');
  });

  testWidgets('limit: a fourth preset offers Pro, buying unlocks it', (
    tester,
  ) async {
    final h = Harness(tester);
    await h.start();
    await h.tap(find.byTooltip('Settings'));
    await h.tapText('My presets');
    for (var n = 1; n <= 3; n++) {
      await h.tapText('New preset');
      for (final (i, v) in ['P$n', '200', '230', '20', '50'].indexed) {
        await tester.enterText(find.byType(TextField).at(i), v);
      }
      await tester.pump();
      await h.tapText('Save');
    }
    expect(find.text('3 of 3 free'), findsOneWidget);
    await h.tapText('New preset');
    expect(find.text('Name'), findsNothing);
    await h.shot('light-pro');
    h.store.out.add(StoreEvent.owned);
    await h.settle();
    expect(find.textContaining('of 3 free'), findsNothing);
  });

  testWidgets('limit: long reading screens open', (tester) async {
    final h = Harness(tester);
    await h.start();
    await h.tap(find.byTooltip('Settings'));
    await h.tapText('Privacy policy');
    await h.waitFor(find.text('Your files'));
    await h.shot('light-privacy');
    await h.tap(find.byTooltip('Back'));
    await h.tapText('About exam specs');
    await h.shot('light-about');
  });
}
