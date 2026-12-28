import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'models/crop_models.dart';
import 'photo_picker_service.dart';

/// Browser photo picker using a hidden file input.
class PlatformPhotoPickerService implements PhotoPickerService {
  @override
  Future<PhotoSelection?> pickPhoto(PhotoPickSource source) async {
    final input = web.HTMLInputElement()
      ..type = 'file'
      ..accept = 'image/jpeg,image/png'
      ..multiple = false;
    if (source == PhotoPickSource.camera) {
      input.setAttribute('capture', 'environment');
    }

    final selected = Completer<web.File?>();
    input.onchange = (web.Event _) {
      final files = input.files;
      selected.complete(
        files == null || files.length == 0 ? null : files.item(0),
      );
    }.toJS;
    input.click();

    final file = await selected.future;
    if (file == null) return null;

    final buffer = await file.arrayBuffer().toDart;
    final bytes = buffer.toDart.asUint8List();
    final mime = PhotoSelection.detectMime(bytes);
    if (mime == null) {
      throw const PhotoPickerUnavailableException();
    }
    return PhotoSelection(bytes: bytes, fileName: file.name, mimeType: mime);
  }
}
