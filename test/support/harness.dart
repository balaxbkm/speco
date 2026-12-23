import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speco/app.dart';
import 'package:speco/core/platform/gateways.dart';
import 'package:speco/core/storage/prefs.dart';
import 'package:speco/features/editor/application/editor_controller.dart';
import 'package:speco/features/editor/data/image_processor_service.dart';
import 'package:speco/features/monetization/application/monetization_service.dart';
import 'package:speco/features/monetization/data/ads_gateway.dart';
import 'package:speco/features/monetization/data/store_gateway.dart';

class FakeMedia implements MediaGateway {
  FakeMedia(this.root);
  final Directory root;
  Uint8List? next;

  /// A photo taken while Android had closed the app.
  Uint8List? lost;

  /// Leaves the camera open for good, as if the app was closed behind it.
  bool stuck = false;
  List<Uint8List> many = [];
  MediaFailure? fail;
  final saved = <String, int>{}, shared = <String>[];
  final files = <String, Uint8List>{};

  /// Pages in every picked PDF. None means a damaged or locked file.
  List<({Uint8List rgba, int width, int height})> pdf = [];

  /// Holds back the pages of a PDF until it completes, like a slow phone.
  Completer<void>? gate;

  @override
  Future<Uint8List?> pickImage({required bool camera}) async {
    if (camera && fail == MediaFailure.cameraDenied) {
      throw const MediaException(MediaFailure.cameraDenied);
    }
    if (stuck) return Completer<Uint8List?>().future;
    return next;
  }

  @override
  Future<List<Uint8List>> pickImages() async => many;
  @override
  Future<List<Uint8List>> pickPdfs() async => many;
  @override
  Future<Uint8List?> recoverLostImage() async => lost;
  @override
  Stream<({Uint8List rgba, int width, int height})> pdfPages(
    Uint8List _,
  ) async* {
    if (pdf.isEmpty) throw const MediaException(MediaFailure.unreadable);
    for (final p in pdf) {
      await gate?.future;
      yield p;
    }
  }

  @override
  Future<void> saveImage(File f) async {
    if (fail == MediaFailure.noSpace) {
      throw const MediaException(MediaFailure.noSpace);
    }
    saved[f.uri.pathSegments.last] = f.lengthSync();
    files[f.uri.pathSegments.last] = f.readAsBytesSync();
  }

  @override
  Future<bool> savePdf(Uint8List b, String name) async {
    saved[name] = b.length;
    files[name] = b;
    return true;
  }

  @override
  Future<bool> share(File f, String mime, Rect? origin) async {
    shared.add(f.uri.pathSegments.last);
    return true;
  }

  @override
  Future<Directory> storage() async => root;
  @override
  Future<Directory> temp() async => root;
}

class FakeAds implements AdsGateway {
  int shown = 0;
  @override
  Future<bool> start() async => true;
  @override
  void preloadInterstitial() {}
  @override
  Future<bool> showInterstitial() async => ++shown > 0;
  @override
  Future<bool> needsPrivacyOptions() async => false;
  @override
  Future<void> showPrivacyOptions() async {}
  @override
  void dispose() {}
}

class FakeStore implements StoreGateway {
  final out = StreamController<StoreEvent>.broadcast();
  @override
  Stream<StoreEvent> get events => out.stream;
  @override
  Future<String?> price() async => null;
  @override
  Future<void> buy() async => out.add(StoreEvent.owned);
  @override
  Future<void> restore() async {}
}

bool _fonts = false;

class Harness {
  Harness(this.tester);
  final WidgetTester tester;
  late FakeMedia media;
  late SharedPreferences prefs;
  final ads = FakeAds(), store = FakeStore();
  final _boundary = GlobalKey();

  static const shots = String.fromEnvironment('SHOTS');

  Future<void> start({
    Size size = const Size(360, 800),
    double text = 1,
    bool dark = false,
    Map<String, Object> saved = const {},
    ImageProcessorService? processor,
    Uint8List? lost,
  }) async {
    if (!_fonts) {
      _fonts = true;
      await tester.runAsync(() async {
        for (final (family, files) in [
          (
            'Inter',
            ['Inter-Regular', 'Inter-Medium', 'Inter-SemiBold', 'Inter-Bold'],
          ),
          ('SpecoIcons', ['SpecoIcons']),
        ]) {
          final loader = FontLoader(family);
          for (final f in files) {
            loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
          }
          await loader.load();
        }
      });
    }
    rootBundle.clear();
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = size * 2
      ..padding = const FakeViewPadding(top: 48, bottom: 32)
      ..viewPadding = const FakeViewPadding(top: 48, bottom: 32);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final root = Directory.systemTemp.createTempSync('speco_test');
    addTearDown(() => root.deleteSync(recursive: true));
    media = FakeMedia(root)..lost = lost;
    SharedPreferences.setMockInitialValues({
      'settings.theme': dark ? 'dark' : 'light',
      ...saved,
    });
    prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          mediaProvider.overrideWithValue(media),
          adsGatewayProvider.overrideWithValue(ads),
          storeGatewayProvider.overrideWithValue(store),
          if (processor != null)
            imageProcessorProvider.overrideWithValue(processor),
        ],
        child: RepaintBoundary(key: _boundary, child: const SpecoApp()),
      ),
    );
    await settle();
  }

  /// Lets real image and isolate work finish between frames.
  Future<void> settle([int rounds = 12]) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> waitFor(Finder f, {bool gone = false}) async {
    // Real time, so a busy machine only makes this slower.
    final clock = Stopwatch()..start();
    while (clock.elapsed < const Duration(seconds: 25)) {
      if (f.evaluate().isEmpty == gone) return settle(4);
      await settle(1);
    }
    fail('Timed out waiting for $f');
  }

  bool _missing(Finder f) {
    try {
      return f.evaluate().isEmpty;
    } on StateError {
      return true;
    }
  }

  Future<void> tap(Finder f) async {
    // Lists build lazily, so scroll like a person would.
    for (var i = 0; i < 12 && _missing(f); i++) {
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -200));
      await settle(2);
    }
    await tester.ensureVisible(f);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(f);
    await settle();
  }

  /// Scrolls the current screen to its top.
  Future<void> top() async {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 5000));
    await settle();
  }

  /// The phone's own back button.
  Future<void> back() async {
    await tester.binding.handlePopRoute();
    await settle();
  }

  /// From Home to a finished photo on the result screen.
  Future<void> makePhoto() async {
    media.next = await portrait();
    await tapText('IBPS / SBI');
    await tap(find.text('200×230 px').first);
    await tapText('Gallery');
    await waitFor(find.text('Portal Ready'));
    await tapText('Create file');
    await waitFor(find.text('Ready to upload'));
  }

  Future<void> tapText(String s) => tap(find.text(s).last);

  Future<void> shot(String name) async {
    if (shots.isEmpty) return;
    await tester.runAsync(() async {
      final b =
          _boundary.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final i = await b.toImage(pixelRatio: 2);
      final d = await i.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(d!.buffer.asUint8List());
    });
  }

  Future<Uint8List> draw(
    int w,
    int h,
    void Function(Canvas, Size) paint,
  ) async => (await tester.runAsync(() async {
    final r = ui.PictureRecorder();
    paint(Canvas(r), Size(w.toDouble(), h.toDouble()));
    final i = await r.endRecording().toImage(w, h);
    return (await i.toByteData(format: ui.ImageByteFormat.png))!.buffer
        .asUint8List();
  }))!;

  Future<Uint8List> portrait() => draw(1200, 1600, (c, s) {
    final p = Paint()..color = const Color(0xFFD8C79A);
    c.drawRect(Offset.zero & s, p);
    c.drawOval(
      const Rect.fromLTWH(150, 1130, 900, 900),
      p..color = const Color(0xFF335A48),
    );
    c.drawRect(
      const Rect.fromLTWH(500, 950, 200, 260),
      p..color = const Color(0xFFA9714A),
    );
    c.drawOval(
      const Rect.fromLTWH(320, 330, 560, 640),
      p..color = const Color(0xFF1C1A19),
    );
    c.drawOval(
      const Rect.fromLTWH(360, 430, 480, 640),
      p..color = const Color(0xFFC08457),
    );
    for (final x in [500.0, 700.0]) {
      c.drawCircle(Offset(x, 720), 22, p..color = const Color(0xFF1C1A19));
    }
    c.drawArc(
      const Rect.fromLTWH(510, 800, 180, 110),
      .3,
      2.5,
      false,
      Paint()
        ..color = const Color(0xFF7A3B2A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12,
    );
  });

  Future<Uint8List> signature() => draw(1500, 700, (c, s) {
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF3EAD0), Color(0xFF9C9377)],
        ).createShader(Offset.zero & s),
    );
    final path = Path()
      ..moveTo(250, 450)
      ..cubicTo(400, 100, 520, 80, 480, 460)
      ..cubicTo(560, 250, 640, 240, 650, 430)
      ..cubicTo(720, 250, 800, 260, 800, 430)
      ..cubicTo(900, 60, 960, 60, 930, 440)
      ..cubicTo(1000, 260, 1080, 330, 1250, 370);
    c.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF3A3F6B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.round,
    );
  });

  Future<Uint8List> certificate() => draw(1000, 1414, (c, s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFFDFDFB));
    final p = Paint()..color = const Color(0xFF333333);
    c.drawCircle(
      const Offset(500, 170),
      60,
      Paint()..color = const Color(0xFFC79A3A),
    );
    c.drawRect(const Rect.fromLTWH(280, 280, 440, 30), p);
    for (var i = 0; i < 12; i++) {
      c.drawRect(
        Rect.fromLTWH(130, 400 + i * 60, i % 4 == 3 ? 450 : 740, 12),
        p,
      );
    }
  });
}
