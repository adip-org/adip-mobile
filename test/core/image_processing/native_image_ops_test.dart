import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:adip_mobile/core/image_processing/native_image_ops.dart';

void main() {
  test('NativeImageOps resizes RGBA buffer accurately', () {
    const srcW = 40;
    const srcH = 30;
    const dstW = 10;
    const dstH = 8;

    final src = Uint8List(srcW * srcH * 4);
    for (var i = 0; i < src.length; i += 4) {
      src[i] = 100;
      src[i + 1] = 180;
      src[i + 2] = 60;
      src[i + 3] = 255;
    }

    final resized = NativeImageOps.instance.resizeRgbaBilinear(
      src: src,
      srcWidth: srcW,
      srcHeight: srcH,
      dstWidth: dstW,
      dstHeight: dstH,
    );

    expect(resized.length, dstW * dstH * 4);
    expect(resized[0], 100);
    expect(resized[1], 180);
    expect(resized[2], 60);
    expect(resized[3], 255);
  });

  test(
    'NativeImageOps returns input buffer unchanged when dimensions match',
    () {
      final buf = Uint8List.fromList([1, 2, 3, 4]);
      final out = NativeImageOps.instance.resizeRgbaBilinear(
        src: buf,
        srcWidth: 1,
        srcHeight: 1,
        dstWidth: 1,
        dstHeight: 1,
      );
      expect(identical(out, buf), isTrue);
    },
  );
}
