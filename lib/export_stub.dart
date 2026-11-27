import 'dart:typed_data';

/// Fallback for platforms without a file system or DOM.
Future<String?> savePng(Uint8List bytes, String fileName) async => null;
