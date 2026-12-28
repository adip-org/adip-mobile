import 'dart:math' as math;
import 'dart:typed_data';

/// Pure-Dart image kernels for web, where `dart:ffi` is unavailable.
class NativeImageOps {
  NativeImageOps._();

  static final NativeImageOps instance = NativeImageOps._();

  bool get isNativeLoaded => false;

  /// Resizes an RGBA8888 pixel buffer from [srcWidth]x[srcHeight] to
  /// [dstWidth]x[dstHeight] with the Dart fallback.
  Uint8List resizeRgbaBilinear({
    required Uint8List src,
    required int srcWidth,
    required int srcHeight,
    required int dstWidth,
    required int dstHeight,
  }) {
    if (srcWidth <= 0 || srcHeight <= 0 || dstWidth <= 0 || dstHeight <= 0) {
      return Uint8List(0);
    }
    if (srcWidth == dstWidth && srcHeight == dstHeight) {
      return src;
    }
    return resizeRgbaBilinearDart(
      src: src,
      srcWidth: srcWidth,
      srcHeight: srcHeight,
      dstWidth: dstWidth,
      dstHeight: dstHeight,
    );
  }

  /// Pure-Dart fallback implementing the same 16.16 fixed-point bilinear resize.
  static Uint8List resizeRgbaBilinearDart({
    required Uint8List src,
    required int srcWidth,
    required int srcHeight,
    required int dstWidth,
    required int dstHeight,
  }) {
    final dst = Uint8List(dstWidth * dstHeight * 4);
    final scaleX = dstWidth > 1
        ? (((srcWidth - 1) << 16) ~/ (dstWidth - 1))
        : 0;
    final scaleY = dstHeight > 1
        ? (((srcHeight - 1) << 16) ~/ (dstHeight - 1))
        : 0;

    for (var y = 0; y < dstHeight; y++) {
      final fy = y * scaleY;
      final y0 = fy >> 16;
      final y1 = math.min(y0 + 1, srcHeight - 1);
      final wy = (fy & 0xFFFF) >> 8;
      final iwy = 256 - wy;

      final row0 = y0 * srcWidth * 4;
      final row1 = y1 * srcWidth * 4;
      var out = y * dstWidth * 4;

      var fx = 0;
      for (var x = 0; x < dstWidth; x++) {
        final x0 = fx >> 16;
        final x1 = math.min(x0 + 1, srcWidth - 1);
        final wx = (fx & 0xFFFF) >> 8;
        final iwx = 256 - wx;

        final w00 = iwx * iwy;
        final w10 = wx * iwy;
        final w01 = iwx * wy;
        final w11 = wx * wy;

        final p00 = row0 + x0 * 4;
        final p10 = row0 + x1 * 4;
        final p01 = row1 + x0 * 4;
        final p11 = row1 + x1 * 4;

        dst[out++] =
            (src[p00] * w00 +
                src[p10] * w10 +
                src[p01] * w01 +
                src[p11] * w11 +
                32768) >>
            16;
        dst[out++] =
            (src[p00 + 1] * w00 +
                src[p10 + 1] * w10 +
                src[p01 + 1] * w01 +
                src[p11 + 1] * w11 +
                32768) >>
            16;
        dst[out++] =
            (src[p00 + 2] * w00 +
                src[p10 + 2] * w10 +
                src[p01 + 2] * w01 +
                src[p11 + 2] * w11 +
                32768) >>
            16;
        dst[out++] =
            (src[p00 + 3] * w00 +
                src[p10 + 3] * w10 +
                src[p01 + 3] * w01 +
                src[p11 + 3] * w11 +
                32768) >>
            16;

        fx += scaleX;
      }
    }
    return dst;
  }
}
