import 'dart:io';

import 'package:image/image.dart' as image;

const _fullIconPaths = [
  'assets/icons/app_icon.png',
  'web/favicon.png',
  'web/icons/Icon-192.png',
  'web/icons/Icon-512.png',
  'web/icons/Icon-maskable-192.png',
  'web/icons/Icon-maskable-512.png',
];

const _foregroundPaths = [
  'assets/icons/app_icon_foreground.png',
  'android/app/src/main/res/drawable-mdpi/ic_launcher_foreground.png',
  'android/app/src/main/res/drawable-hdpi/ic_launcher_foreground.png',
  'android/app/src/main/res/drawable-xhdpi/ic_launcher_foreground.png',
  'android/app/src/main/res/drawable-xxhdpi/ic_launcher_foreground.png',
  'android/app/src/main/res/drawable-xxxhdpi/ic_launcher_foreground.png',
];

final _markPaths = <List<(double, double)>>[
  [(30.25, 77.75), (30.25, 32.5), (52.75, 32.5), (52.75, 55), (61.5, 55)],
  [(72.5, 55), (79.5, 55), (79.5, 77.75), (57, 77.75), (57, 68)],
];

void main() {
  final fullIcons = [
    ..._fullIconPaths,
    ..._pngsIn('android/app/src/main/res', prefix: 'mipmap-'),
    ..._pngsIn('ios/Runner/Assets.xcassets/AppIcon.appiconset'),
    ..._pngsIn('macos/Runner/Assets.xcassets/AppIcon.appiconset'),
  ];

  for (final path in fullIcons) {
    _replace(path, foregroundOnly: false);
  }
  for (final path in _foregroundPaths) {
    _replace(path, foregroundOnly: true);
  }
}

Iterable<String> _pngsIn(String root, {String? prefix}) sync* {
  final directory = Directory(root);
  if (!directory.existsSync()) return;
  for (final entity in directory.listSync(recursive: true)) {
    if (entity is! File || !entity.path.toLowerCase().endsWith('.png')) {
      continue;
    }
    final normalized = entity.path.replaceAll('\\', '/');
    if (prefix == null || normalized.contains('/$prefix')) yield normalized;
  }
}

void _replace(String path, {required bool foregroundOnly}) {
  final file = File(path);
  final existing = image.decodePng(file.readAsBytesSync());
  if (existing == null || existing.width != existing.height) {
    throw StateError('Expected a square PNG at $path');
  }

  final size = existing.width;
  final workingSize = size < 256 ? size * 4 : size;
  final canvas = image.Image(
    width: workingSize,
    height: workingSize,
    numChannels: 4,
  );
  if (!foregroundOnly) {
    image.fill(canvas, color: image.ColorRgba8(13, 13, 15, 255));
  }
  _drawMark(canvas);

  final output = workingSize == size
      ? canvas
      : image.copyResize(
          canvas,
          width: size,
          height: size,
          interpolation: image.Interpolation.cubic,
        );
  file.writeAsBytesSync(image.encodePng(output, level: 9));
}

void _drawMark(image.Image canvas) {
  final scale = canvas.width / 108;
  final radius = 9.75 * scale / 2;
  final white = image.ColorRgba8(255, 255, 255, 255);

  for (final path in _markPaths) {
    for (var index = 0; index < path.length - 1; index++) {
      final start = path[index];
      final end = path[index + 1];
      final x1 = start.$1 * scale;
      final y1 = start.$2 * scale;
      final x2 = end.$1 * scale;
      final y2 = end.$2 * scale;
      final horizontal = (y1 - y2).abs() < 0.01;
      image.fillRect(
        canvas,
        x1: ((x1 < x2 ? x1 : x2) - (horizontal ? 0 : radius)).round(),
        y1: ((y1 < y2 ? y1 : y2) - (horizontal ? radius : 0)).round(),
        x2: ((x1 > x2 ? x1 : x2) + (horizontal ? 0 : radius)).round(),
        y2: ((y1 > y2 ? y1 : y2) + (horizontal ? radius : 0)).round(),
        color: white,
      );
    }

    for (final point in path) {
      image.fillCircle(
        canvas,
        x: (point.$1 * scale).round(),
        y: (point.$2 * scale).round(),
        radius: radius.round(),
        color: white,
      );
    }
  }
}
