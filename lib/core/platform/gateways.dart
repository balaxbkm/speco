import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

enum MediaFailure { cameraDenied, photosDenied, noSpace, unreadable, failed }

class MediaException implements Exception {
  const MediaException(this.reason);
  final MediaFailure reason;
}

/// Phone features behind one interface, so screens can be tested without
/// plugins.
abstract interface class MediaGateway {
  Future<Uint8List?> pickImage({required bool camera});
  Future<List<Uint8List>> pickImages();
  Future<List<Uint8List>> pickPdfs();

  /// Android can close the app while the camera is open.
  Future<Uint8List?> recoverLostImage();

  /// Page pictures of a PDF, as RGBA.
  Stream<({Uint8List rgba, int width, int height})> pdfPages(Uint8List pdf);

  Future<void> saveImage(File file);

  /// Returns false if the user closed the save dialog.
  Future<bool> savePdf(Uint8List bytes, String name);

  /// Returns false if the share sheet was closed without sharing.
  Future<bool> share(File file, String mime, Rect? origin);

  Future<Directory> storage();
  Future<Directory> temp();
}

final mediaProvider = Provider<MediaGateway>((ref) => PhoneMedia());

class PhoneMedia implements MediaGateway {
  final _picker = ImagePicker();

  @override
  Future<Uint8List?> pickImage({required bool camera}) async {
    try {
      final f = await _picker.pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        requestFullMetadata: false,
      );
      return await f?.readAsBytes();
    } on PlatformException catch (e) {
      throw MediaException(
        e.code.contains('camera_access')
            ? MediaFailure.cameraDenied
            : MediaFailure.failed,
      );
    }
  }

  @override
  Future<List<Uint8List>> pickImages() async => [
    for (final f in await _picker.pickMultiImage(requestFullMetadata: false))
      await f.readAsBytes(),
  ];

  @override
  Future<List<Uint8List>> pickPdfs() async => [
    for (final f in await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    ))
      await f.readAsBytes(),
  ];

  @override
  Future<Uint8List?> recoverLostImage() async {
    if (!Platform.isAndroid) return null;
    final lost = await _picker.retrieveLostData();
    return await lost.files?.firstOrNull?.readAsBytes();
  }

  @override
  Stream<({Uint8List rgba, int width, int height})> pdfPages(
    Uint8List pdf,
  ) async* {
    var count = 0;
    try {
      await for (final p in Printing.raster(pdf, dpi: 200)) {
        count++;
        yield (rgba: p.pixels, width: p.width, height: p.height);
      }
    } catch (_) {
      throw const MediaException(MediaFailure.unreadable);
    }
    if (count == 0) throw const MediaException(MediaFailure.unreadable);
  }

  @override
  Future<void> saveImage(File file) async {
    try {
      if (!await Gal.hasPermission() && !await Gal.requestPermission()) {
        throw const MediaException(MediaFailure.photosDenied);
      }
      await Gal.putImage(file.path);
    } on GalException catch (e) {
      throw MediaException(switch (e.type) {
        GalExceptionType.permissionDenied => MediaFailure.photosDenied,
        GalExceptionType.notEnoughSpace => MediaFailure.noSpace,
        _ => MediaFailure.failed,
      });
    }
  }

  @override
  Future<bool> savePdf(Uint8List bytes, String name) async {
    try {
      return await FilePicker.saveFile(
            fileName: name,
            bytes: bytes,
            mimeType: 'application/pdf',
          ) !=
          null;
    } catch (_) {
      throw const MediaException(MediaFailure.failed);
    }
  }

  @override
  Future<bool> share(File file, String mime, Rect? origin) async {
    try {
      final r = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: mime)],
          sharePositionOrigin: origin,
        ),
      );
      // Some Android share targets do not report back.
      return r.status != ShareResultStatus.dismissed;
    } catch (_) {
      throw const MediaException(MediaFailure.failed);
    }
  }

  @override
  Future<Directory> storage() => getApplicationSupportDirectory();
  @override
  Future<Directory> temp() => getTemporaryDirectory();
}

/// Encodes a page picture as a high-quality working copy.
///
/// Android draws PDF pages on a transparent background, and PNGs can be
/// transparent too, so the page is laid on white. [rgba] is premultiplied.
Uint8List encodeWorkingJpeg(Uint8List rgba, int width, int height) {
  final rgb = Uint8List(width * height * 3);
  for (var i = 0, o = 0; o < rgb.length; i += 4) {
    final paper = 255 - rgba[i + 3];
    for (var c = 0; c < 3; c++) {
      final v = rgba[i + c] + paper;
      rgb[o++] = v > 255 ? 255 : v;
    }
  }
  return img.encodeJpg(
    img.Image.fromBytes(width: width, height: height, bytes: rgb.buffer),
    quality: 92,
  );
}
