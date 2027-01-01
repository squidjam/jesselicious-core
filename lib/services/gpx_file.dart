import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../models/route_track.dart';
import 'workout_import.dart';

const maxGpxBytes = 10 * 1024 * 1024;

bool looksLikeGpx(List<int> bytes) {
  final head = utf8.decode(bytes.take(2048).toList(), allowMalformed: true);
  return RegExp(r'<(?:[\w.-]+:)?gpx(?:\s|>)', caseSensitive: false).hasMatch(head);
}

({List<Uint8List> gpx, List<Uint8List> fits}) activityFilesFromZip(List<int> bytes, {int depth = 0}) {
  const maxTotalBytes = 128 * 1024 * 1024;
  const maxFitBytes = 32 * 1024 * 1024;
  const maxEntries = 1000;
  var total = 0, entries = 0;
  final gpx = <Uint8List>[], fits = <Uint8List>[];
  void read(List<int> input, int depth) {
    if (input.length > maxTotalBytes) throw const FormatException('Activity archive is too large');
    final directory = ZipDirectory();
    try {
      for (final header in directory.headers(InputMemoryStream(input), verify: true)) {
        if (++entries > maxEntries) throw const FormatException('Activity archive has too many entries');
        final name = header.filename.toLowerCase();
        final mode = header.externalFileAttributes >> 16;
        if (mode & 0xf000 == 0xa000) continue;
        if (!name.endsWith('.gpx') && !name.endsWith('.fit') && !(depth < 2 && name.endsWith('.zip'))) {
          continue;
        }
        if (header.uncompressedSize < 0 ||
            header.uncompressedSize >
                (name.endsWith('.gpx')
                    ? maxGpxBytes
                    : name.endsWith('.fit')
                    ? maxFitBytes
                    : maxTotalBytes)) {
          throw const FormatException('Activity archive entry is too large');
        }
        total += header.uncompressedSize;
        if (total > maxTotalBytes) throw const FormatException('Activity archive expands beyond its limit');
        final zipFile = header.file;
        if (zipFile == null || zipFile.uncompressedSize != header.uncompressedSize) {
          throw const FormatException('Invalid activity archive entry');
        }
        zipFile
          ..verify = true
          ..throwOnError = true;
        final content = ArchiveFile.file(header.filename, header.uncompressedSize, zipFile).readBytes();
        if (content == null) throw const FormatException('Unable to read activity archive entry');
        if (name.endsWith('.zip')) {
          read(content, depth + 1);
        } else if (name.endsWith('.fit')) {
          fits.add(content);
        } else {
          gpx.add(content);
        }
      }
      if (directory.filePosition < 0) throw const FormatException('Invalid ZIP archive');
    } on ArchiveException catch (error) {
      throw FormatException('Invalid activity archive: $error');
    } on RangeError {
      throw const FormatException('Invalid activity archive');
    }
  }

  read(bytes, depth);
  return (gpx: gpx, fits: fits);
}

List<String> gpxFilesFromZip(List<int> bytes, {int depth = 0}) => [
  for (final gpx in activityFilesFromZip(bytes, depth: depth).gpx) utf8.decode(gpx, allowMalformed: true),
];

ImportResult parseGpxFiles(Iterable<Object> files, {DateTime? now}) {
  final sessions = <ParsedSession>[];
  for (final file in files) {
    final Uint8List bytes;
    if (file is String) {
      bytes = Uint8List.fromList(utf8.encode(file));
    } else if (file is List<int>) {
      bytes = Uint8List.fromList(file);
    } else {
      throw const FormatException('GPX input must be text or bytes');
    }
    if (bytes.length > maxGpxBytes) throw const FormatException('GPX file is too large');
    final text = utf8.decode(bytes);
    if (RegExp(r'<!DOCTYPE', caseSensitive: false).hasMatch(text)) {
      throw const FormatException('GPX document types are not supported');
    }
    final XmlDocument document;
    try {
      document = XmlDocument.parse(text);
    } on XmlParserException catch (error) {
      throw FormatException('Invalid GPX: ${error.message}');
    }
    final root = document.rootElement;
    if (root.name.local != 'gpx') throw const FormatException('Not a GPX document');
    final metadata = _children(root, 'metadata').firstOrNull;
    final fileTime = metadata == null
        ? null
        : DateTime.tryParse(_childText(metadata, 'time') ?? '')?.toLocal();
    final tracks = _children(root, 'trk').toList();
    final entries = tracks.isNotEmpty ? tracks : _children(root, 'rte').toList();
    for (final entry in entries) {
      final samples = <RouteSample>[];
      final segments = _children(entry, 'trkseg').toList();
      final pointGroups = segments.isEmpty ? [entry] : segments;
      for (final (segment, group) in pointGroups.indexed) {
        for (final point in group.childElements.where(
          (e) => e.name.local == 'trkpt' || e.name.local == 'rtept',
        )) {
          final lat = double.tryParse(point.getAttribute('lat') ?? '');
          final lon = double.tryParse(point.getAttribute('lon') ?? '');
          if (lat == null || lon == null) throw const FormatException('GPX point lacks valid coordinates');
          if (samples.length >= 100000) throw const FormatException('GPX has too many points');
          final hrElements = point.descendants.whereType<XmlElement>().where(
            (element) => element.name.local == 'hr' || element.name.local == 'heartrate',
          );
          samples.add(
            RouteSample(
              lat,
              lon,
              time: DateTime.tryParse(_childText(point, 'time') ?? '')?.toLocal(),
              ele: double.tryParse(_childText(point, 'ele') ?? ''),
              hr: int.tryParse(hrElements.firstOrNull?.innerText.trim() ?? ''),
              seg: segment,
            ),
          );
        }
      }
      final built = RouteTrack.fromSamples(samples);
      if (built == null) continue;
      final seconds = built.movingSec > 0 ? built.movingSec : built.elapsedSec;
      final km = built.meters / 1000;
      final day = built.end ?? (fileTime ?? now ?? DateTime.now()).add(Duration(seconds: sessions.length));
      final session = ParsedSession(
        day,
        built.elapsedSec,
        hrAvg: built.hrAvg,
        hrMax: built.hrMax,
        route: built.track,
        atEnd: true,
      );
      session.exercises.add(
        ParsedExercise(_activity(_childText(entry, 'type'), km, seconds), null)
          ..sets.add(
            ParsedSet(0, 0, sec: seconds > 0 ? seconds : null, km: double.parse(km.toStringAsFixed(3))),
          ),
      );
      sessions.add(session);
    }
  }
  return ImportResult(ImportFormat.gpx, sessions);
}

List<ParsedSession> parseGpx(String text, {DateTime? now}) =>
    parseGpxFiles([utf8.encode(text)], now: now).sessions;

Iterable<XmlElement> _children(XmlElement parent, String name) =>
    parent.childElements.where((element) => element.name.local == name);

String? _childText(XmlElement parent, String name) => _children(parent, name).firstOrNull?.innerText.trim();

String _activity(String? type, double km, int seconds) {
  final value = (type ?? '').toLowerCase();
  bool has(List<String> terms) => terms.any(value.contains);
  if (value == '1' || has(['cycl', 'bike', 'biking', 'ride', 'bici', 'velo', 'vélo', 'rad', 'cicl'])) {
    return 'Outdoor Cycling';
  }
  if (value == '4' || has(['hik', 'sender', 'wander', 'rando', 'trek', 'escurs'])) return 'Hiking';
  if (value == '10' || has(['walk', 'camin', 'paseo', 'marche', 'geh', 'spazier', 'cammin'])) {
    return 'Walking';
  }
  if (value == '9' || has(['run', 'jog', 'corr', 'course', 'lauf', 'trail'])) return 'Outdoor Run';
  final speed = seconds > 0 ? km * 3600 / seconds : 0;
  if (speed >= 15) return 'Outdoor Cycling';
  if (speed > 0 && speed < 6.5) return 'Walking';
  return 'Outdoor Run';
}
