import 'dart:ffi';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' hide Size;

import 'models/crop_models.dart';

enum PhotoPickSource { camera, gallery }

class PhotoPickerUnavailableException implements Exception {
  const PhotoPickerUnavailableException();
}

/// Abstraction for picking/capturing a real JPEG/PNG photo from the device.
abstract class PhotoPickerService {
  Future<PhotoSelection?> pickPhoto(PhotoPickSource source);
}

final class _OpenFileNameW extends Struct {
  @Uint32()
  external int lStructSize;
  external Pointer<Void> hwndOwner;
  external Pointer<Void> hInstance;
  external Pointer<Uint16> lpstrFilter;
  external Pointer<Uint16> lpstrCustomFilter;
  @Uint32()
  external int nMaxCustFilter;
  @Uint32()
  external int nFilterIndex;
  external Pointer<Uint16> lpstrFile;
  @Uint32()
  external int nMaxFile;
  external Pointer<Uint16> lpstrFileTitle;
  @Uint32()
  external int nMaxFileTitle;
  external Pointer<Uint16> lpstrInitialDir;
  external Pointer<Uint16> lpstrTitle;
  @Uint32()
  external int flags;
  @Uint16()
  external int nFileOffset;
  @Uint16()
  external int nFileExtension;
  external Pointer<Uint16> lpstrDefExt;
  external Pointer<Void> lCustData;
  external Pointer<Void> lpfnHook;
  external Pointer<Uint16> lpTemplateName;
  external Pointer<Void> pvReserved;
  @Uint32()
  external int dwReserved;
  @Uint32()
  external int flagsEx;
}

typedef _GetOpenFileNameWNative = Int32 Function(Pointer<_OpenFileNameW>);
typedef _GetOpenFileNameWDart = int Function(Pointer<_OpenFileNameW>);
typedef _CallocNative = Pointer<Void> Function(Size num, Size size);
typedef _CallocDart = Pointer<Void> Function(int num, int size);
typedef _FreeNative = Void Function(Pointer<Void> ptr);
typedef _FreeDart = void Function(Pointer<Void> ptr);

/// Platform photo picker: uses the native `com.farmwise.adip/photo_picker`
/// channel on mobile, and direct Win32 FFI (`comdlg32.dll` `GetOpenFileNameW`)
/// on Windows desktop to avoid spawning a heavy PowerShell subprocess.
class PlatformPhotoPickerService implements PhotoPickerService {
  static const _channel = MethodChannel('com.farmwise.adip/photo_picker');

  @override
  Future<PhotoSelection?> pickPhoto(PhotoPickSource source) async {
    if (!kIsWeb && Platform.isWindows) {
      return _pickOnWindowsFfi();
    }
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'pickPhoto',
        {'source': source.name},
      );
      if (result == null) return null;
      final bytes = result['bytes'];
      final fileName = result['fileName'] as String? ?? 'crop_photo.jpg';
      if (bytes is! Uint8List) return null;
      final mime = PhotoSelection.detectMime(bytes) ?? 'image/jpeg';
      return PhotoSelection(bytes: bytes, fileName: fileName, mimeType: mime);
    } on MissingPluginException {
      throw const PhotoPickerUnavailableException();
    } on PlatformException {
      throw const PhotoPickerUnavailableException();
    }
  }

  Future<PhotoSelection?> _pickOnWindowsFfi() async {
    final selectedPath = _openWindowsFileDialog();
    if (selectedPath == null || selectedPath.isEmpty) return null;

    final file = File(selectedPath);
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    final mime = PhotoSelection.detectMime(bytes) ?? 'image/jpeg';
    return PhotoSelection(
      bytes: bytes,
      fileName: selectedPath.split(RegExp(r'[/\\]')).last,
      mimeType: mime,
    );
  }

  static String? _openWindowsFileDialog() {
    try {
      final comdlg = DynamicLibrary.open('comdlg32.dll');
      final libc = DynamicLibrary.open('ucrtbase.dll');
      final getOpenFileName = comdlg
          .lookupFunction<_GetOpenFileNameWNative, _GetOpenFileNameWDart>(
            'GetOpenFileNameW',
          );
      final calloc = libc.lookupFunction<_CallocNative, _CallocDart>('calloc');
      final free = libc.lookupFunction<_FreeNative, _FreeDart>('free');

      const maxPathChars = 4096;
      const filterStr =
          'Image Files (*.jpg;*.jpeg;*.png)\u0000*.jpg;*.jpeg;*.png\u0000\u0000';
      const titleStr = 'Choose a crop photo\u0000';

      final fileBuf = calloc(maxPathChars, 2).cast<Uint16>();
      final filterBuf = _allocUtf16(calloc, filterStr);
      final titleBuf = _allocUtf16(calloc, titleStr);
      final ofn = calloc(1, sizeOf<_OpenFileNameW>()).cast<_OpenFileNameW>();

      try {
        ofn.ref
          ..lStructSize = sizeOf<_OpenFileNameW>()
          ..lpstrFilter = filterBuf
          ..nFilterIndex = 1
          ..lpstrFile = fileBuf
          ..nMaxFile = maxPathChars
          ..lpstrTitle = titleBuf
          // OFN_PATHMUSTEXIST | OFN_FILEMUSTEXIST | OFN_NOCHANGEDIR
          ..flags = 0x00000800 | 0x00001000 | 0x00000008;

        final ok = getOpenFileName(ofn);
        if (ok == 0) return null;
        return _readUtf16(fileBuf, maxPathChars);
      } finally {
        free(fileBuf.cast());
        free(filterBuf.cast());
        free(titleBuf.cast());
        free(ofn.cast());
      }
    } catch (_) {
      throw const PhotoPickerUnavailableException();
    }
  }

  static Pointer<Uint16> _allocUtf16(_CallocDart calloc, String s) {
    final units = s.codeUnits;
    final ptr = calloc(units.length, 2).cast<Uint16>();
    ptr.asTypedList(units.length).setAll(0, units);
    return ptr;
  }

  static String _readUtf16(Pointer<Uint16> ptr, int maxChars) {
    final view = ptr.asTypedList(maxChars);
    final end = view.indexOf(0);
    final slice = end < 0 ? view : view.sublist(0, end);
    return String.fromCharCodes(slice);
  }
}
