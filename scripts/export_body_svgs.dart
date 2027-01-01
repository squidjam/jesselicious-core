import 'dart:convert';
import 'dart:io';

import 'package:xml/xml.dart';

import 'package:jesselicious/catalog/body_art.dart' show BodyArt;
import 'package:jesselicious/catalog/body_svg.dart' as standard;
import 'package:jesselicious/catalog/body_svg_female.dart' as female;
import 'package:jesselicious/catalog/body_variant_b_back.dart' as legacy_back;
import 'package:jesselicious/catalog/body_variant_b_front.dart' as legacy_front;
import 'package:jesselicious/catalog/body_variants.dart';

const _width = 535.0;
const _height = 462.0;
const _muscleFill = '#9b8b82';
const _bodyMain = '#302d2a';
const _bodyLite = '#514841';
const _hitColors = [
  '#e76f51',
  '#f4a261',
  '#e9c46a',
  '#90be6d',
  '#43aa8b',
  '#4d908e',
  '#577590',
  '#6d597a',
  '#b56576',
  '#ff6b6b',
  '#84a59d',
  '#f6bd60',
];

String _number(num value) => value % 1 == 0 ? value.toInt().toString() : '$value';

String _xml(String value) =>
    value.replaceAll('&', '&amp;').replaceAll('"', '&quot;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

String _clipDefinitions() {
  final headInner = [
    for (var index = 0; index < female.femaleHeadInner.length; index++)
      '<path id="female-head-inner-${index + 1}" data-layer="head-inner-clip" d="${_xml(female.femaleHeadInner[index])}"/>',
  ].join('\n');
  final cutY = female.femaleHeadCut;
  final cutHeight = _height * 2 - cutY;
  return '''
<defs>
  <clipPath id="upper-body-region" clipPathUnits="userSpaceOnUse">
    <path clip-rule="evenodd" d="M-${_number(_width)} -${_number(_height)} H${_number(_width * 2)} V${_number(_height * 2)} H-${_number(_width)} Z M70 190 H160 L175 230 L200 462 H30 L55 230 Z M366 190 H456 L471 230 L496 462 H326 L351 230 Z"/>
  </clipPath>
  <clipPath id="lower-body-region" clipPathUnits="userSpaceOnUse">
    <path d="M70 190 H160 L175 230 L200 462 H30 L55 230 Z M366 190 H456 L471 230 L496 462 H326 L351 230 Z"/>
  </clipPath>
  <clipPath id="female-base-region" clipPathUnits="userSpaceOnUse">
    <rect x="-${_number(_width)}" y="${_number(cutY)}" width="${_number(_width * 3)}" height="${_number(cutHeight)}"/>
  </clipPath>
  <clipPath id="female-muscle-region" clipPathUnits="userSpaceOnUse">
    <rect x="-${_number(_width)}" y="${_number(cutY)}" width="${_number(_width * 3)}" height="${_number(cutHeight)}"/>
    $headInner
  </clipPath>
</defs>''';
}

String _document(String title, String description, String contents) =>
    '''<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" width="${_number(_width)}" height="${_number(_height)}" viewBox="0 0 ${_number(_width)} ${_number(_height)}" role="img" aria-labelledby="svg-title svg-description">
  <title id="svg-title">${_xml(title)}</title>
  <desc id="svg-description">${_xml(description)} Coordinates use the original 535 by 462 body-map viewBox.</desc>
  ${_clipDefinitions()}
  $contents
</svg>
''';

void _pathGroup(
  StringBuffer out, {
  required String id,
  required String layer,
  required List<String> paths,
  required String fill,
  String? muscleId,
  double opacity = 1,
}) {
  if (paths.isEmpty) return;
  final muscle = muscleId == null ? '' : ' data-muscle-id="${_xml(muscleId)}"';
  out.write('<g id="${_xml(id)}" data-layer="${_xml(layer)}"$muscle fill="$fill"');
  if (opacity != 1) out.write(' fill-opacity="$opacity"');
  out.writeln('>');
  for (var index = 0; index < paths.length; index++) {
    out.writeln('  <path id="${_xml(id)}-${index + 1}" d="${_xml(paths[index])}"/>');
  }
  out.writeln('</g>');
}

void _appendBodyBase(StringBuffer out, BodyArt art, String prefix) {
  final baseClip = art.head.isEmpty ? '' : ' clip-path="url(#female-base-region)"';
  out.writeln('<g id="${_xml(prefix)}-body-base"$baseClip>');
  _pathGroup(out, id: '$prefix-base-main', layer: 'base-main', paths: art.base, fill: _bodyMain);
  _pathGroup(out, id: '$prefix-base-lite', layer: 'base-lite', paths: art.lite, fill: _bodyLite);
  out.writeln('</g>');
  if (art.head.isNotEmpty) {
    _pathGroup(out, id: '$prefix-head', layer: 'head', paths: art.head, fill: _bodyLite);
  }
}

void _appendMuscleFills(StringBuffer out, BodyArt art, String prefix) {
  final muscleClip = art.headInner.isEmpty ? '' : ' clip-path="url(#female-muscle-region)"';
  out.writeln('<g id="${_xml(prefix)}-muscle-fills"$muscleClip>');
  for (final entry in art.fills.entries) {
    _pathGroup(
      out,
      id: '$prefix-muscle-${entry.key}',
      layer: 'muscle-fill',
      muscleId: entry.key,
      paths: entry.value,
      fill: _muscleFill,
    );
  }
  out.writeln('</g>');
}

void _appendArtwork(StringBuffer out, BodyArt art, String prefix) {
  if (art.upper != null && art.lower != null) {
    out.writeln('<g id="${_xml(prefix)}-upper-half" clip-path="url(#upper-body-region)">');
    _appendArtwork(out, art.upper!, '$prefix-upper');
    out.writeln('</g>');
    out.writeln('<g id="${_xml(prefix)}-lower-half" clip-path="url(#lower-body-region)">');
    _appendArtwork(out, art.lower!, '$prefix-lower');
    out.writeln('</g>');
    return;
  }
  _appendBodyBase(out, art, prefix);
  _appendMuscleFills(out, art, prefix);
}

void _appendHitRegions(StringBuffer out, BodyArt art, String prefix) {
  if (art.upper != null && art.lower != null) {
    out.writeln('<g id="${_xml(prefix)}-upper-half" clip-path="url(#upper-body-region)">');
    _appendHitRegions(out, art.upper!, '$prefix-upper');
    out.writeln('</g>');
    out.writeln('<g id="${_xml(prefix)}-lower-half" clip-path="url(#lower-body-region)">');
    _appendHitRegions(out, art.lower!, '$prefix-lower');
    out.writeln('</g>');
    return;
  }

  _appendBodyBase(out, art, prefix);
  final muscleClip = art.headInner.isEmpty ? '' : ' clip-path="url(#female-muscle-region)"';
  out.writeln('<g id="${_xml(prefix)}-hit-regions" data-layer="hit-regions"$muscleClip>');
  var colorIndex = 0;
  for (final entry in art.fills.entries) {
    final paths = art.hits[entry.key] ?? entry.value;
    _pathGroup(
      out,
      id: '$prefix-hit-${entry.key}',
      layer: 'hit-region',
      muscleId: entry.key,
      paths: paths,
      fill: _hitColors[colorIndex++ % _hitColors.length],
      opacity: 0.62,
    );
  }
  out.writeln('</g>');
}

void _appendRawLayers(
  StringBuffer out, {
  required String prefix,
  required List<String> base,
  required List<String> lite,
  required Map<String, List<String>> fills,
}) {
  out.writeln('<g id="${_xml(prefix)}-body-base">');
  _pathGroup(out, id: '$prefix-base-main', layer: 'base-main', paths: base, fill: _bodyMain);
  _pathGroup(out, id: '$prefix-base-lite', layer: 'base-lite', paths: lite, fill: _bodyLite);
  out.writeln('</g>');
  out.writeln('<g id="${_xml(prefix)}-muscle-fills">');
  for (final entry in fills.entries) {
    _pathGroup(
      out,
      id: '$prefix-muscle-${entry.key}',
      layer: 'muscle-fill',
      muscleId: entry.key,
      paths: entry.value,
      fill: _muscleFill,
    );
  }
  out.writeln('</g>');
}

void _appendRawHits(
  StringBuffer out, {
  required String prefix,
  required Map<String, List<String>> fills,
  required Map<String, List<String>> hits,
}) {
  out.writeln('<g id="${_xml(prefix)}-hit-regions" data-layer="hit-regions">');
  var colorIndex = 0;
  for (final entry in fills.entries) {
    _pathGroup(
      out,
      id: '$prefix-hit-${entry.key}',
      layer: 'hit-region',
      muscleId: entry.key,
      paths: hits[entry.key] ?? entry.value,
      fill: _hitColors[colorIndex++ % _hitColors.length],
      opacity: 0.62,
    );
  }
  out.writeln('</g>');
}

void _writeSvg(String path, String title, String description, String contents) {
  final svg = _document(title, description, contents);
  final root = XmlDocument.parse(svg).rootElement;
  if (root.name.local != 'svg' || root.getAttribute('viewBox') != '0 0 535 462') {
    throw StateError('Generated SVG has an unexpected root or viewBox: $path');
  }
  for (final element in root.findAllElements('path')) {
    if (element.getAttribute('d')?.trim().isNotEmpty != true) {
      throw StateError('Generated SVG contains a path without geometry: $path');
    }
  }
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(svg, encoding: utf8);
}

void main() {
  if (!File('lib/catalog/body_svg.dart').existsSync()) {
    throw StateError('Run this exporter from the repository root.');
  }

  final exports = <String, BodyArt>{
    'variant-a-female': bodyVariantA,
    'variant-b-standard-upper-female-lower': bodyVariantB,
    'variant-c-standard': bodyVariantC,
    'variant-d-female-upper-standard-lower': bodyVariantD,
  };

  for (final entry in exports.entries) {
    final prefix = entry.key;
    final artwork = StringBuffer();
    _appendArtwork(artwork, entry.value, prefix);
    _writeSvg(
      'assets/body_maps/variants/$prefix.svg',
      prefix,
      'Visible body base, lite, head, and grouped muscle-fill geometry. Muscle fills use a neutral reference color.',
      artwork.toString(),
    );

    final hits = StringBuffer();
    _appendHitRegions(hits, entry.value, prefix);
    _writeSvg(
      'assets/body_maps/hit-regions/$prefix-hit-regions.svg',
      '$prefix hit regions',
      'Tappable hit geometry, grouped by the same muscle IDs as the visible fill paths; colors are only for identification.',
      hits.toString(),
    );
  }

  final standardArt = StringBuffer();
  _appendRawLayers(
    standardArt,
    prefix: 'standard',
    base: standard.bodyBaseMain,
    lite: standard.bodyBaseLite,
    fills: standard.muscleFills,
  );
  _writeSvg(
    'assets/body_maps/source/standard.svg',
    'Standard source layers',
    'Original standard body path collections, grouped into base-main, base-lite, and muscle-fill groups by muscle ID.',
    standardArt.toString(),
  );

  final femaleArt = StringBuffer();
  femaleArt.writeln('<g id="female-body-base" clip-path="url(#female-base-region)">');
  _pathGroup(
    femaleArt,
    id: 'female-base-main',
    layer: 'base-main',
    paths: female.femaleBaseMain,
    fill: _bodyMain,
  );
  _pathGroup(
    femaleArt,
    id: 'female-base-lite',
    layer: 'base-lite',
    paths: female.femaleBaseLite,
    fill: _bodyLite,
  );
  femaleArt.writeln('</g>');
  _pathGroup(femaleArt, id: 'female-head', layer: 'head', paths: female.femaleHead, fill: _bodyLite);
  femaleArt.writeln('<g id="female-muscle-fills" clip-path="url(#female-muscle-region)">');
  for (final entry in female.femaleFills.entries) {
    _pathGroup(
      femaleArt,
      id: 'female-muscle-${entry.key}',
      layer: 'muscle-fill',
      muscleId: entry.key,
      paths: entry.value,
      fill: _muscleFill,
    );
  }
  femaleArt.writeln('</g>');
  _writeSvg(
    'assets/body_maps/source/female.svg',
    'Female source layers',
    'Original female base, lite, head, head-inner clipping paths, and muscle fills. The female head cut starts at y=${female.femaleHeadCut}.',
    femaleArt.toString(),
  );

  final legacyArt = StringBuffer();
  _appendRawLayers(
    legacyArt,
    prefix: 'legacy-b-front',
    base: legacy_front.bFrontBase,
    lite: legacy_front.bFrontLite,
    fills: legacy_front.bFrontFills,
  );
  _appendRawLayers(
    legacyArt,
    prefix: 'legacy-b-back',
    base: legacy_back.bBackBase,
    lite: legacy_back.bBackLite,
    fills: legacy_back.bBackFills,
  );
  _writeSvg(
    'assets/body_maps/legacy/variant-b-front-back.svg',
    'Legacy body variant B, front and back',
    'Additional body path catalogs in body_variant_b_front.dart and body_variant_b_back.dart. They are preserved in their original shared 535 by 462 coordinate space.',
    legacyArt.toString(),
  );

  final legacyHits = StringBuffer();
  _appendRawLayers(
    legacyHits,
    prefix: 'legacy-b-front',
    base: legacy_front.bFrontBase,
    lite: legacy_front.bFrontLite,
    fills: legacy_front.bFrontFills,
  );
  _appendRawHits(
    legacyHits,
    prefix: 'legacy-b-front',
    fills: legacy_front.bFrontFills,
    hits: legacy_front.bFrontHits,
  );
  _appendRawLayers(
    legacyHits,
    prefix: 'legacy-b-back',
    base: legacy_back.bBackBase,
    lite: legacy_back.bBackLite,
    fills: legacy_back.bBackFills,
  );
  _appendRawHits(
    legacyHits,
    prefix: 'legacy-b-back',
    fills: legacy_back.bBackFills,
    hits: legacy_back.bBackHits,
  );
  _writeSvg(
    'assets/body_maps/legacy/variant-b-front-back-hit-regions.svg',
    'Legacy body variant B hit regions',
    'Legacy fill geometry and matching hit regions shown together; these older hit maps currently alias their fill maps.',
    legacyHits.toString(),
  );
}
