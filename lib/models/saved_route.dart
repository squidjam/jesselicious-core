import 'route_track.dart';

class SavedRoute {
  const SavedRoute({
    required this.id,
    required this.name,
    required this.activityType,
    required this.recordedAt,
    required this.durationSec,
    required this.track,
  });

  final String id;
  final String name;
  final String activityType;
  final DateTime recordedAt;
  final int durationSec;
  final RouteTrack track;

  double get distanceMeters => track.length;

  Map<String, dynamic> toJson() => {
    'id': id,
    'n': name,
    if (activityType.isNotEmpty) 'type': activityType,
    'at': recordedAt.toIso8601String(),
    if (durationSec > 0) 'dur': durationSec,
    'rt': track.toJson(),
  };

  factory SavedRoute.fromJson(Map<String, dynamic> json) {
    final track = RouteTrack.fromJson(json['rt']);
    if (track == null) throw const FormatException('Saved route has no track');
    return SavedRoute(
      id: json['id'] as String,
      name: json['n'] as String,
      activityType: json['type'] as String? ?? '',
      recordedAt: DateTime.parse(json['at'] as String),
      durationSec: (json['dur'] as num?)?.toInt() ?? 0,
      track: track,
    );
  }
}
