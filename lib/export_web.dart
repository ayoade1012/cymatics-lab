import 'dart:convert';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Triggers a browser download using a data URL.
Future<String?> savePng(Uint8List bytes, String fileName) async {
  final dataUrl = 'data:image/png;base64,${base64Encode(bytes)}';
  final anchor = web.HTMLAnchorElement()
    ..href = dataUrl
    ..download = fileName;
  anchor.click();
  return null;
}
