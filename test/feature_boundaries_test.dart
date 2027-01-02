import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Jesselicious feature packages depend only on contracts and Dart libraries', () {
    final packages = Directory('packages');
    final featurePackages = packages
        .listSync()
        .whereType<Directory>()
        .where((directory) => _name(directory.path).startsWith('jesselicious_'))
        .toList();

    expect(featurePackages.map((directory) => _name(directory.path)), contains('jesselicious_contracts'));

    for (final package in featurePackages) {
      final packageRoot = Directory(package.path).absolute;
      final pubspec = File('${packageRoot.path}${Platform.pathSeparator}pubspec.yaml');
      if (pubspec.existsSync()) {
        final lines = pubspec.readAsLinesSync();
        final start = lines.indexOf('dependencies:');
        if (start >= 0) {
          final dependencies = <String>[];
          for (var index = start + 1; index < lines.length && lines[index].startsWith(' '); index++) {
            final match = RegExp(r'^  ([a-zA-Z0-9_]+):').firstMatch(lines[index]);
            if (match != null) dependencies.add(match.group(1)!);
          }
          expect(
            dependencies,
            everyElement('jesselicious_contracts'),
            reason: '${_name(package.path)} has an app or unrelated runtime dependency',
          );
        }
      }

      final library = Directory('${packageRoot.path}${Platform.pathSeparator}lib');
      if (!library.existsSync()) continue;
      for (final entity in library.listSync(recursive: true).whereType<File>()) {
        if (!entity.path.endsWith('.dart')) continue;
        final source = entity.readAsStringSync();
        for (final directive in RegExp(
          r'^\s*(?:import|export|part)\s+([^;]*);',
          multiLine: true,
          dotAll: true,
        ).allMatches(source)) {
          final uris = RegExp(r'''['"]([^'"]+)['"]''').allMatches(directive.group(1)!);
          for (final uriMatch in uris) {
            final uri = uriMatch.group(1)!;
            if (uri.startsWith('dart:') || uri.startsWith('package:jesselicious_contracts/')) continue;
            if (uri.startsWith('package:')) {
              fail('${entity.path} imports forbidden package URI $uri');
            }

            final target = File.fromUri(Uri.file(entity.absolute.path).resolve(uri)).absolute.path;
            final root = packageRoot.path;
            expect(
              target.startsWith('$root${Platform.pathSeparator}'),
              isTrue,
              reason: '${entity.path} reaches outside its package through $uri',
            );
          }
        }
      }
    }
  });
}

String _name(String path) => path.split(Platform.pathSeparator).last;
