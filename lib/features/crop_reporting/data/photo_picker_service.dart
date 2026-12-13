import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'models/crop_models.dart';

enum PhotoPickSource { camera, gallery }

class PhotoPickerUnavailableException implements Exception {
  const PhotoPickerUnavailableException();
}

/// Abstraction for picking/capturing a real JPEG/PNG photo from the device.
abstract class PhotoPickerService {
  Future<PhotoSelection?> pickPhoto(PhotoPickSource source);
}

/// Platform photo picker: uses the native `com.farmwise.adip/photo_picker`
/// channel on mobile, and the native Windows file dialog when running on
/// Windows desktop so real JPEG/PNG files can be selected without extra plugins.
class PlatformPhotoPickerService implements PhotoPickerService {
  static const _channel = MethodChannel('com.farmwise.adip/photo_picker');

  @override
  Future<PhotoSelection?> pickPhoto(PhotoPickSource source) async {
    if (!kIsWeb && Platform.isWindows) {
      return _pickOnWindows();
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

  Future<PhotoSelection?> _pickOnWindows() async {
    const script = r'''
Add-Type -AssemblyName System.Windows.Forms
$dlg = New-Object System.Windows.Forms.OpenFileDialog
$dlg.Filter = "Image Files (*.jpg;*.jpeg;*.png)|*.jpg;*.jpeg;*.png"
$dlg.Title = "Choose a crop photo"
if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
  Write-Output $dlg.FileName
}
''';
    final res = await Process.run('powershell', [
      '-NoProfile',
      '-STA',
      '-Command',
      script,
    ]);
    if (res.exitCode != 0) {
      throw const PhotoPickerUnavailableException();
    }
    final selectedPath = res.stdout.toString().trim();
    if (selectedPath.isEmpty) return null;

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
}
