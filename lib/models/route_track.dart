import 'dart:math' as math;

class RoutePoint {
  const RoutePoint(this.lat, this.lon, {this.t, this.ele, this.seg = 0});

  final double lat;
  final double lon;
  final int? t;
  final double? ele;
  final int seg;
}

class RouteSample {
  const RouteSample(this.lat, this.lon, {this.time, this.ele, this.hr, this.seg = 0});

  final double lat;
  final double lon;
  final DateTime? time;
  final double? ele;
  final int? hr;
  final int seg;
}

class RouteBuild {
  RouteBuild(
    this.track,
    this.meters,
    this.movingSec,
    this.elapsedSec,
    this.start,
    this.end,
    this.hrAvg,
    this.hrMax,
  );

  final RouteTrack track;
  final double meters;
  final int movingSec;
  final int elapsedSec;
  final DateTime? start;
  final DateTime? end;
  final int? hrAvg;
  final int? hrMax;
}

const kKmPerMile = 1.609344;

double geoMeters(double lat1, double lon1, double lat2, double lon2) {
  const radius = 6371008.8;
  final p1 = lat1 * math.pi / 180;
  final p2 = lat2 * math.pi / 180;
  final dp = p2 - p1;
  final dl = (lon2 - lon1) * math.pi / 180;
  final a =
      math.sin(dp / 2) * math.sin(dp / 2) + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) * math.sin(dl / 2);
  return 2 * radius * math.asin(math.min(1, math.sqrt(a)));
}

class RouteTrack {
  RouteTrack(this.points, {this.climb = 0, this.kmSplits = const [], this.miSplits = const []});

  static const maxPoints = 500;
  final List<RoutePoint> points;
  final int climb;
  final List<int> kmSplits;
  final List<int> miSplits;

  bool get hasTime => points.isNotEmpty && points.every((p) => p.t != null);
  bool get hasEle => points.isNotEmpty && points.every((p) => p.ele != null);

  double get length {
    var meters = 0.0;
    for (var i = 1; i < points.length; i++) {
      if (points[i - 1].seg != points[i].seg) continue;
      meters += geoMeters(points[i - 1].lat, points[i - 1].lon, points[i].lat, points[i].lon);
    }
    return meters;
  }

  bool get isLoop {
    if (points.length < 3 || points.any((p) => p.seg != points.first.seg)) return false;
    final first = points.first;
    final last = points.last;
    return geoMeters(first.lat, first.lon, last.lat, last.lon) < math.max(60, length * 0.03);
  }

  List<int> splitsFor(bool miles) => miles ? miSplits : kmSplits;

  static RouteBuild? fromSamples(List<RouteSample> raw, {int? climb}) {
    if (raw.length > 100000) throw const FormatException('Route has too many samples');
    final samples = [
      for (final s in raw)
        if (s.lat.isFinite &&
            s.lon.isFinite &&
            s.lat.abs() <= 90 &&
            s.lon.abs() <= 180 &&
            !(s.lat == 0 && s.lon == 0))
          s,
    ];
    if (samples.length < 2) return null;
    final timed = samples.every((s) => s.time != null) && samples.last.time!.isAfter(samples.first.time!);
    final withElevation = samples.every((s) => s.ele != null && s.ele!.isFinite);
    final distance = List<double>.filled(samples.length, 0);
    final moving = List<double>.filled(samples.length, 0);
    for (var i = 1; i < samples.length; i++) {
      final a = samples[i - 1], b = samples[i];
      final sameSegment = a.seg == b.seg;
      final meters = sameSegment ? geoMeters(a.lat, a.lon, b.lat, b.lon) : 0.0;
      distance[i] = distance[i - 1] + meters;
      final seconds = timed && sameSegment ? b.time!.difference(a.time!).inMilliseconds / 1000 : 0.0;
      moving[i] = moving[i - 1] + (seconds > 0 && seconds <= 120 && meters / seconds >= 0.4 ? seconds : 0);
    }
    if (distance.last < 20) return null;
    List<int> splits(double unit) {
      if (!timed) return const [];
      final result = <int>[];
      var next = unit, previous = 0.0;
      for (var i = 1; i < samples.length && result.length < 400; i++) {
        while (distance[i] >= next && distance[i] > distance[i - 1] && result.length < 400) {
          final fraction = (next - distance[i - 1]) / (distance[i] - distance[i - 1]);
          final elapsed = moving[i - 1] + (moving[i] - moving[i - 1]) * fraction;
          result.add((elapsed - previous).round());
          previous = elapsed;
          next += unit;
        }
      }
      return result;
    }

    final start = timed ? samples.first.time : null;
    final selected = _simplify(samples);
    final points = [
      for (final i in selected)
        RoutePoint(
          samples[i].lat,
          samples[i].lon,
          t: timed ? samples[i].time!.difference(start!).inSeconds : null,
          ele: withElevation ? samples[i].ele : null,
          seg: samples[i].seg,
        ),
    ];
    var calculatedClimb = 0;
    if (withElevation) {
      var first = 0, last = 0, sum = 0.0, up = 0.0;
      double? base;
      for (var i = 0; i < samples.length; i++) {
        while (last < samples.length && distance[last] - distance[i] <= 40) {
          sum += samples[last++].ele!;
        }
        while (distance[i] - distance[first] > 40) {
          sum -= samples[first++].ele!;
        }
        final height = sum / (last - first);
        base ??= height;
        if (height - base >= 2) {
          up += height - base;
          base = height;
        } else if (base - height >= 2) {
          base = height;
        }
      }
      calculatedClimb = up.round();
    }
    final heartRates = [
      for (final s in samples)
        if (s.hr != null && s.hr! > 30 && s.hr! < 240) s.hr!,
    ];
    final track = RouteTrack(
      points,
      climb: climb ?? calculatedClimb,
      kmSplits: splits(1000),
      miSplits: splits(1000 * kKmPerMile),
    );
    return RouteBuild(
      track,
      distance.last,
      moving.last.round(),
      timed ? samples.last.time!.difference(start!).inSeconds : 0,
      start,
      timed ? samples.last.time : null,
      heartRates.isEmpty ? null : (heartRates.reduce((a, b) => a + b) / heartRates.length).round(),
      heartRates.isEmpty ? null : heartRates.reduce(math.max),
    );
  }

  static List<int> _simplify(List<RouteSample> samples) {
    if (samples.length <= maxPoints) return List.generate(samples.length, (i) => i);
    final selected = samples.length <= 10000
        ? List.generate(samples.length, (i) => i)
        : List.generate(10000, (i) => (i * (samples.length - 1) / 9999).round());
    final boundaries = <int>{0, samples.length - 1};
    for (var i = 1; i < samples.length; i++) {
      if (samples[i].seg != samples[i - 1].seg) boundaries.addAll([i - 1, i]);
    }
    if (boundaries.length > maxPoints) throw const FormatException('Route has too many segments');
    final candidates = {...selected, ...boundaries}.toList()..sort();
    final latitude = samples.first.lat * math.pi / 180;
    final xs = [
      for (final i in candidates) (samples[i].lon - samples.first.lon) * 111320 * math.cos(latitude),
    ];
    final ys = [for (final i in candidates) (samples[i].lat - samples.first.lat) * 110540];
    List<int> run(double tolerance) {
      final keep = List<bool>.filled(candidates.length, false);
      final breaks = <int>[0];
      for (var i = 1; i < candidates.length; i++) {
        if (samples[candidates[i]].seg != samples[candidates[i - 1]].seg) breaks.addAll([i - 1, i]);
      }
      breaks.add(candidates.length - 1);
      for (final index in breaks) {
        keep[index] = true;
      }
      final stack = <(int, int)>[for (var i = 0; i + 1 < breaks.length; i += 2) (breaks[i], breaks[i + 1])];
      while (stack.isNotEmpty) {
        final (a, b) = stack.removeLast();
        final dx = xs[b] - xs[a], dy = ys[b] - ys[a];
        final length = math.sqrt(dx * dx + dy * dy);
        var worst = tolerance;
        var at = -1;
        for (var i = a + 1; i < b; i++) {
          final d = length < 1e-9
              ? math.sqrt(math.pow(xs[i] - xs[a], 2) + math.pow(ys[i] - ys[a], 2))
              : (dy * xs[i] - dx * ys[i] + xs[b] * ys[a] - ys[b] * xs[a]).abs() / length;
          if (d > worst) {
            worst = d;
            at = i;
          }
        }
        if (at >= 0) {
          keep[at] = true;
          stack.add((a, at));
          stack.add((at, b));
        }
      }
      return [
        for (var i = 0; i < keep.length; i++)
          if (keep[i]) candidates[i],
      ];
    }

    var tolerance = 1.5;
    var simplified = run(tolerance);
    while (simplified.length > maxPoints) {
      tolerance *= 1.5;
      simplified = run(tolerance);
    }
    return simplified;
  }

  Map<String, dynamic> toJson() {
    final encoded = StringBuffer();
    final withTime = hasTime, withElevation = hasEle;
    var lat = 0, lon = 0, time = 0, elevation = 0;
    for (final point in points) {
      final nextLat = (point.lat * 1e5).round();
      final nextLon = (point.lon * 1e5).round();
      _put(encoded, nextLat - lat);
      _put(encoded, nextLon - lon);
      lat = nextLat;
      lon = nextLon;
      if (withTime) {
        _put(encoded, point.t! - time);
        time = point.t!;
      }
      if (withElevation) {
        final nextElevation = point.ele!.round();
        _put(encoded, nextElevation - elevation);
        elevation = nextElevation;
      }
    }
    return {
      'p': encoded.toString(),
      if (withTime || withElevation) 'f': '${withTime ? 't' : ''}${withElevation ? 'e' : ''}',
      if (climb > 0) 'c': climb,
      if (kmSplits.isNotEmpty) 'sk': kmSplits,
      if (miSplits.isNotEmpty) 'sm': miSplits,
      if (points.isNotEmpty && points.any((p) => p.seg != points.first.seg))
        'b': [
          for (var i = 1; i < points.length; i++)
            if (points[i].seg != points[i - 1].seg) i,
        ],
    };
  }

  static RouteTrack? fromJson(Object? raw) {
    if (raw == null) return null;
    if (raw is! Map || raw['p'] is! String || (raw['p'] as String).isEmpty) {
      throw const FormatException('Invalid route data');
    }
    final encoded = raw['p'] as String;
    final flags = raw['f'];
    if (flags != null && flags is! String) throw const FormatException('Invalid route flags');
    final time = (flags as String? ?? '').contains('t');
    final elevation = (flags ?? '').contains('e');
    var index = 0;
    int next() {
      var value = 0, shift = 0;
      while (true) {
        if (index >= encoded.length || shift > 35) throw const FormatException('Invalid route encoding');
        final char = encoded.codeUnitAt(index++) - 63;
        if (char < 0 || char > 63) throw const FormatException('Invalid route encoding');
        value |= (char & 31) << shift;
        if (char < 32) return value.isOdd ? ~(value >> 1) : value >> 1;
        shift += 5;
      }
    }

    final rawBreaks = raw['b'];
    if (rawBreaks != null && (rawBreaks is! List || rawBreaks.any((value) => value is! int || value <= 0))) {
      throw const FormatException('Invalid route segments');
    }
    final breakIndices = rawBreaks == null ? <int>{} : (rawBreaks as List).cast<int>().toSet();
    final points = <RoutePoint>[];
    var segment = 0;
    var lat = 0, lon = 0, t = 0, ele = 0;
    while (index < encoded.length) {
      if (points.length >= 10000) throw const FormatException('Route has too many points');
      lat += next();
      lon += next();
      if (time) t += next();
      if (elevation) ele += next();
      if (lat.abs() > 9000000 || lon.abs() > 18000000) {
        throw const FormatException('Invalid route coordinates');
      }
      if (breakIndices.contains(points.length)) segment++;
      points.add(
        RoutePoint(
          lat / 1e5,
          lon / 1e5,
          t: time ? t : null,
          ele: elevation ? ele.toDouble() : null,
          seg: segment,
        ),
      );
    }
    if (points.length < 2) throw const FormatException('Route has fewer than two points');
    if (breakIndices.any((value) => value >= points.length)) {
      throw const FormatException('Invalid route segments');
    }
    List<int> readSplits(Object? value) {
      if (value == null) return const [];
      if (value is! List || value.any((e) => e is! num)) {
        throw const FormatException('Invalid route splits');
      }
      return [for (final item in value) (item as num).toInt()];
    }

    final climb = raw['c'];
    if (climb != null && climb is! num) throw const FormatException('Invalid route climb');
    return RouteTrack(
      points,
      climb: (climb as num?)?.toInt() ?? 0,
      kmSplits: readSplits(raw['sk']),
      miSplits: readSplits(raw['sm']),
    );
  }
}

void _put(StringBuffer buffer, int value) {
  var encoded = value < 0 ? ~(value << 1) : value << 1;
  while (encoded >= 32) {
    buffer.writeCharCode((32 | (encoded & 31)) + 63);
    encoded >>= 5;
  }
  buffer.writeCharCode(encoded + 63);
}
