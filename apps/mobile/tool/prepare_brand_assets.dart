import 'dart:io';
import 'package:image/image.dart' as image;

/// Produce platform-sized assets from the original, without changing its artwork.
void main() {
  const directory = 'assets/branding';
  final source = image.decodePng(
    File('$directory/freshlife-mark.png').readAsBytesSync(),
  );
  if (source == null) {
    throw StateError('The FreshLife brand source is not a valid PNG.');
  }
  final launcher = image.Image(width: 1024, height: 1024, numChannels: 3);
  image.fill(launcher, color: image.ColorRgb8(7, 28, 24));
  image.compositeImage(
    launcher,
    image.copyResize(
      source,
      width: 1024,
      height: 1024,
      interpolation: image.Interpolation.cubic,
    ),
  );
  File('$directory/launcher.png').writeAsBytesSync(image.encodePng(launcher));
  for (final layout in [
    (name: 'splash', canvas: 768, artwork: 640),
    (name: 'splash-android12', canvas: 1152, artwork: 820),
  ]) {
    final canvas = image.Image(
      width: layout.canvas,
      height: layout.canvas,
      numChannels: 4,
    );
    image.fill(canvas, color: image.ColorRgba8(0, 0, 0, 0));
    final artwork = image.copyResize(
      source,
      width: layout.artwork,
      height: layout.artwork,
      interpolation: image.Interpolation.cubic,
    );
    final offset = (layout.canvas - layout.artwork) ~/ 2;
    image.compositeImage(canvas, artwork, dstX: offset, dstY: offset);
    File(
      '$directory/${layout.name}.png',
    ).writeAsBytesSync(image.encodePng(canvas));
  }
  stdout.writeln(
    'Prepared opaque launcher and transparent, mask-safe splash assets.',
  );
}
