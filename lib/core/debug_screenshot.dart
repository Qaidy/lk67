import 'dart:developer' as developer;
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Debug-only helper: exposes `ext.lk67.screenshot` so a local tool can grab
/// the current frame while the app runs on a headless-ish desktop.
void registerScreenshotExtension() {
  developer.registerExtension('ext.lk67.screenshot', (method, params) async {
    final path = (params['path'] as String?) ?? '/tmp/opencode/lk67_app.png';
    try {
      final binding = WidgetsBinding.instance;
      final view = binding.renderViews.first;
      final layer = view.layer;
      if (layer is! OffsetLayer) {
        return developer.ServiceExtensionResponse.error(
          developer.ServiceExtensionResponse.extensionError,
          'Root layer is not an OffsetLayer: ${layer.runtimeType}',
        );
      }
      final image = await layer.toImage(
        Offset.zero & view.size,
        pixelRatio: 1.0,
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(path).writeAsBytes(data!.buffer.asUint8List());
      return developer.ServiceExtensionResponse.result('{"path":"$path"}');
    } catch (error, stack) {
      return developer.ServiceExtensionResponse.error(
        developer.ServiceExtensionResponse.extensionError,
        '$error\n$stack',
      );
    }
  });
}
