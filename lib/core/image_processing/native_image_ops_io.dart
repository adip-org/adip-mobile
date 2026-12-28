import 'dart:ffi';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

typedef _ResizeNative =
    Void Function(
      Pointer<Uint8> src,
      Int32 srcW,
      Int32 srcH,
      Pointer<Uint8> dst,
      Int32 dstW,
      Int32 dstH,
    );

typedef _ResizeDart =
    void Function(
      Pointer<Uint8> src,
      int srcW,
      int srcH,
      Pointer<Uint8> dst,
      int dstW,
      int dstH,
    );

typedef _CallocNative = Pointer<Uint8> Function(Size num, Size size);
typedef _CallocDart = Pointer<Uint8> Function(int num, int size);
typedef _FreeNative = Void Function(Pointer<Uint8> ptr);
typedef _FreeDart = void Function(Pointer<Uint8> ptr);

/// FFI-accelerated image kernels with pure-Dart fallback for tests and
/// platforms where `adip_image_ops` is not bundled.
class NativeImageOps {
  NativeImageOps._() {
    _tryBind();
  }

  static final NativeImageOps instance = NativeImageOps._();

  _ResizeDart? _nativeResize;
  _CallocDart? _calloc;
  _FreeDart? _free;

  bool get isNativeLoaded =>
      _nativeResize != null && _calloc != null && _free != null;

  void _tryBind() {
    try {
      final libName = Platform.isWindows
          ? 'adip_image_ops.dll'
          : Platform.isAndroid || Platform.isLinux
          ? 'libadip_image_ops.so'
          : null;
      if (libName == null) return;

      final exeDir = File(Platform.resolvedExecutable).parent.path;
      final candidate = Platform.isWindows ? '$exeDir\\$libName' : libName;
      final lib = File(candidate).existsSync()
          ? DynamicLibrary.open(candidate)
          : DynamicLibrary.open(libName);

      final libc = Platform.isWindows
          ? DynamicLibrary.open('ucrtbase.dll')
          : DynamicLibrary.process();

      _nativeResize = lib.lookupFunction<_ResizeNative, _ResizeDart>(
        'resize_rgba_bilinear_fast',
      );
      _calloc = libc.lookupFunction<_CallocNative, _CallocDart>('calloc');
      _free = libc.lookupFunction<_FreeNative, _FreeDart>('free');
    } catch (_) {
      _nativeResize = null;
      _calloc = null;
      _free = null;
    }
  }

  /// Resizes an RGBA8888 pixel buffer from [srcWidth]x[srcHeight] to
  /// [dstWidth]x[dstHeight], using native C++ FFI when available.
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

    final resize = _nativeResize;
    final calloc = _calloc;
    final free = _free;
    if (resize != null && calloc != null && free != null) {
      final dstLength = dstWidth * dstHeight * 4;
      final pSrc = calloc(src.length, 1);
      final pDst = calloc(dstLength, 1);
      if (pSrc != nullptr && pDst != nullptr) {
        try {
          pSrc.asTypedList(src.length).setAll(0, src);
          resize(pSrc, srcWidth, srcHeight, pDst, dstWidth, dstHeight);
          return Uint8List.fromList(pDst.asTypedList(dstLength));
        } finally {
          free(pSrc);
          free(pDst);
        }
      }
      if (pSrc != nullptr) free(pSrc);
      if (pDst != nullptr) free(pDst);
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
