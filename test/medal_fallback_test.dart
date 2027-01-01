import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/widgets/medal.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class _MissingAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => key.startsWith('assets/badges/')
      ? Future.error(FlutterError('Missing test asset: $key'))
      : rootBundle.load(key);
}

void main() {
  testWidgets('a medal without local artwork renders its Jesselicious fallback', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DefaultAssetBundle(
          bundle: _MissingAssetBundle(),
          child: const Medal(id: AwardId.food1, size: 72, locked: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(PhosphorIconsFill.medal), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the 500-workout medal uses its obsidian barbell fallback', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DefaultAssetBundle(
          bundle: _MissingAssetBundle(),
          child: const Medal(id: AwardId.workouts500, size: 72, locked: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(PhosphorIconsFill.barbell), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
