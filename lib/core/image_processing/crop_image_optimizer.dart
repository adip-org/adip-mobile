import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../features/crop_reporting/data/models/crop_models.dart';
import 'native_image_ops.dart';

/// Optimizes crop photos prior to upload so longest edge <= [maxTargetEdge]
/// (staying within the backend 1600px / 5 MiB contract while cutting upload and
/// AI base64 payload overhead). Uses native C++ FFI downscaling when available.
class CropImageOptimizer {
  CropImageOptimizer._();

  static const int maxTargetEdge = 1280;
  static const int _fastPassBytesThreshold = 350 * 1024;

  static Future<PhotoSelection> optimize(PhotoSelection input) async {
    final detectedMime = PhotoSelection.detectMime(input.bytes);
    if (detectedMime == null) return input;

    // Tiny images (e.g. small test fixtures) or compact JPEGs need no rework.
    if (detectedMime == 'image/jpeg' &&
        input.bytes.length <= _fastPassBytesThreshold) {
      return input;
    }

    ui.Codec? codec;
    ui.FrameInfo? frame;
    try {
      codec = await ui.instantiateImageCodec(input.bytes);
      frame = await codec.getNextFrame();
      final srcImage = frame.image;
      final srcW = srcImage.width;
      final srcH = srcImage.height;

      if (srcW <= maxTargetEdge &&
          srcH <= maxTargetEdge &&
          input.bytes.length <= PhotoSelection.maxBytes) {
        return input;
      }

      final scale = maxTargetEdge / math.max(srcW, srcH);
      final dstW = math.max(1, (srcW * scale).round());
      final dstH = math.max(1, (srcH * scale).round());

      final rgbaData = await srcImage.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (rgbaData == null) return input;

      final resizedRgba = NativeImageOps.instance.resizeRgbaBilinear(
        src: rgbaData.buffer.asUint8List(),
        srcWidth: srcW,
        srcHeight: srcH,
        dstWidth: dstW,
        dstHeight: dstH,
      );

      final outImage = await _decodeRgbaImage(resizedRgba, dstW, dstH);
      try {
        final pngBytes = await outImage.toByteData(
          format: ui.ImageByteFormat.png,
        );
        if (pngBytes == null) return input;
        final encoded = pngBytes.buffer.asUint8List();
        if (encoded.length >= input.bytes.length &&
            srcW <= 1600 &&
            srcH <= 1600 &&
            input.bytes.length <= PhotoSelection.maxBytes) {
          return input;
        }
        final baseName = input.fileName.replaceFirst(
          RegExp(r'\.[^.]+$'),
          '',
        );
        return PhotoSelection(
          bytes: encoded,
          fileName: '${baseName.isEmpty ? 'crop_photo' : baseName}.png',
          mimeType: 'image/png',
        );
      } finally {
        outImage.dispose();
      }
    } catch (_) {
      return input;
    } finally {
      frame?.image.dispose();
      codec?.dispose();
    }
  }

  static Future<ui.Image> _decodeRgbaImage(
    Uint8List rgba,
    int width,
    int height,
  ) {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rgba,
      width,
      height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }
}
