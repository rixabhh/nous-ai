import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;

const _canonicalPath =
    'M30.25 77.75V32.5H52.75V55H61.5M72.5 55H79.5V77.75H57V68';
const _androidPath =
    'M30.25,77.75 L30.25,32.5 L52.75,32.5 L52.75,55 L61.5,55 '
    'M72.5,55 L79.5,55 L79.5,77.75 L57,77.75 L57,68';

void main() {
  test('canonical vectors use the same two-path approval-gate geometry', () {
    final svg = File('assets/brand/nous-mark.svg').readAsStringSync();
    final adaptive = File(
      'android/app/src/main/res/drawable/ic_launcher_foreground.xml',
    ).readAsStringSync();
    final monochrome = File(
      'android/app/src/main/res/drawable/ic_launcher_bw.xml',
    ).readAsStringSync();

    expect(svg, contains(_canonicalPath));
    expect(adaptive, contains(_androidPath));
    expect(monochrome, contains(_androidPath));
    expect(svg, isNot(contains('M33.5 77.75V30.25')));
    expect(svg, contains('aria-labelledby="title description"'));
  });

  test(
    'generated full and foreground icons preserve their platform contract',
    () {
      final full = _png('assets/icons/app_icon.png');
      final foreground = _png('assets/icons/app_icon_foreground.png');
      final ios = _png(
        'ios/Runner/Assets.xcassets/AppIcon.appiconset/'
        'Icon-App-1024x1024@1x.png',
      );

      expect(full.width, 1024);
      expect(full.height, 1024);
      expect(ios.width, full.width);
      expect(ios.getPixel(0, 0).a, 255);
      expect(foreground.getPixel(0, 0).a, 0);
      expect(foreground.getPixel(287, 700).a, greaterThan(0));
      expect(foreground.getPixel(634, 521).a, 0);
    },
  );

  test('small web icon remains decodable and non-empty', () {
    final favicon = _png('web/favicon.png');
    final visiblePixels = favicon
        .getBytes(order: image.ChannelOrder.rgba)
        .where((channel) => channel != 0)
        .length;

    expect(favicon.width, 32);
    expect(favicon.height, 32);
    expect(visiblePixels, greaterThan(100));
  });
}

image.Image _png(String path) {
  final decoded = image.decodePng(File(path).readAsBytesSync());
  expect(decoded, isNotNull, reason: '$path must be a valid PNG');
  return decoded!;
}
