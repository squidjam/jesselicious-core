import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

enum ExerciseArtworkProvider {
  original,
  still,
  webp,
  flow;

  String get id => name;

  String get label => switch (this) {
    original => 'Original',
    still => 'Still',
    webp => 'WebP',
    flow => 'Flow',
  };

  static ExerciseArtworkProvider parse(Object? value) =>
      ExerciseArtworkProvider.values.firstWhere(
        (provider) => provider.name == value,
        orElse: () => ExerciseArtworkProvider.original,
      );
}

class ExerciseArtworkMapping {
  const ExerciseArtworkMapping({
    required this.provider,
    required this.format,
    required this.assets,
    required this.sequence,
    required this.frameDuration,
    required this.sourceRevision,
    required this.sourceExerciseId,
  });

  final ExerciseArtworkProvider provider;
  final String format;
  final List<String> assets;
  final List<int> sequence;
  final Duration frameDuration;
  final String sourceRevision;
  final String sourceExerciseId;

  bool get isSequence => format == 'svg-sequence';

  factory ExerciseArtworkMapping.fromJson(
    ExerciseArtworkProvider provider,
    Map<String, dynamic> json,
  ) {
    final assets = [
      ...((json['assets'] as List?) ?? const []).whereType<String>(),
      if (json['asset'] case final String asset) asset,
    ];
    final sequence = ((json['sequence'] as List?) ?? const <Object>[])
        .whereType<num>()
        .map((value) => value.toInt())
        .toList();
    return ExerciseArtworkMapping(
      provider: provider,
      format: json['format'] as String? ?? '',
      assets: assets,
      sequence: sequence.isEmpty
          ? List.generate(assets.length, (index) => index)
          : sequence,
      frameDuration: Duration(
        milliseconds: (json['frameDurationMs'] as num?)?.toInt() ?? 180,
      ),
      sourceRevision: json['sourceRevision'] as String? ?? '',
      sourceExerciseId: json['sourceExerciseId'] as String? ?? '',
    );
  }
}

class ExerciseArtworkManifest {
  ExerciseArtworkManifest._(this._exercises);

  static const assetPath = 'assets/data/exercise_artwork_manifest.json';
  static Future<ExerciseArtworkManifest>? _pending;

  final Map<String, dynamic> _exercises;

  static Future<ExerciseArtworkManifest> load() => _pending ??= _load();

  static Future<ExerciseArtworkManifest> _load() async {
    final raw = await rootBundle.loadString(assetPath);
    return ExerciseArtworkManifest.parse(raw);
  }

  factory ExerciseArtworkManifest.parse(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    if (json['schemaVersion'] != 1) {
      throw const FormatException(
        'Unsupported exercise artwork manifest schema',
      );
    }
    if (json['policy'] case final Map policy) {
      if (policy['runtimeNetworkRequired'] != false) {
        throw const FormatException('Exercise artwork must remain local-only');
      }
      if (policy['allowAmbiguousAutomaticMatches'] != false) {
        throw const FormatException(
          'Ambiguous artwork mappings are not permitted',
        );
      }
    }
    return ExerciseArtworkManifest._(
      (json['exercises'] as Map).cast<String, dynamic>(),
    );
  }

  int get exerciseCount => _exercises.length;

  ExerciseArtworkMapping? mappingFor(
    String exerciseId,
    ExerciseArtworkProvider provider,
  ) {
    if (provider == ExerciseArtworkProvider.original) return null;
    final exercise = _exercises[exerciseId];
    if (exercise is! Map) return null;
    final providers = exercise['providers'];
    if (providers is! Map) return null;
    final raw = providers[provider.id];
    if (raw is! Map ||
        raw['status'] != 'mapped' ||
        raw['approval'] != 'deterministic-exact-match-v1') {
      return null;
    }
    final mapping = ExerciseArtworkMapping.fromJson(
      provider,
      raw.cast<String, dynamic>(),
    );
    return mapping.assets.every((asset) => asset.isNotEmpty) &&
            mapping.assets.isNotEmpty
        ? mapping
        : null;
  }
}
