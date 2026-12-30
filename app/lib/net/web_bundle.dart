import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';

/// The web build, zipped into the native app's assets (`assets/web/web.zip`,
/// made by `tool/bundle_web.sh`), served to browsers that join the room.
class WebBundle {
  WebBundle._(this._files);

  final Map<String, List<int>> _files;

  static Future<WebBundle> load() async {
    final files = <String, List<int>>{};
    try {
      final data = await rootBundle.load('assets/web/web.zip');
      final zip = ZipDecoder().decodeBytes(data.buffer.asUint8List());
      for (final f in zip.files) {
        if (f.isFile) files[f.name] = f.content as List<int>;
      }
    } on Object {
      // Dev builds without the bundle: only native clients can join.
    }
    return WebBundle._(files);
  }

  static const _types = {
    'html': 'text/html; charset=utf-8',
    'js': 'text/javascript',
    'mjs': 'text/javascript',
    'json': 'application/json',
    'wasm': 'application/wasm',
    'css': 'text/css',
    'png': 'image/png',
    'svg': 'image/svg+xml',
    'otf': 'font/otf',
    'ttf': 'font/ttf',
    'ico': 'image/x-icon',
  };

  Future<void> serve(HttpRequest req) async {
    var path = req.uri.path.replaceFirst(RegExp('^/+'), '');
    if (path.isEmpty || !_files.containsKey(path)) path = 'index.html';
    final body = _files[path];
    final res = req.response;
    if (body == null) {
      res.statusCode = HttpStatus.notFound;
      res.write('Web client not bundled in this build.');
    } else {
      final ext = path.split('.').last;
      res.headers.contentType = ContentType.parse(
        _types[ext] ?? 'application/octet-stream',
      );
      // The bundle changes with every app version on the same address.
      res.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
      res.add(body);
    }
    await res.close();
  }
}
