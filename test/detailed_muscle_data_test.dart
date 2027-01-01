import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/detailed_muscles.dart';
import 'package:jesselicious/catalog/gymmane_detailed_muscles.dart' as gymmane;

void main() {
  test('catalog covers the pinned source target IDs without duplicates', () {
    expect(detailedMuscleTargets, hasLength(154));
    expect(detailedMuscleTargetById, hasLength(154));
    expect(detailedMuscleTargetById.keys.toSet(), {
      for (final target in gymmane.DetailedTarget.values) target.id,
    });
    expect(gymmane.kDetailedDefaults, hasLength(419));
    expect(gymmane.kDetailedDefaults.values.fold<int>(0, (total, targets) => total + targets.length), 767);
    expect(
      gymmane.kDetailedDefaults.values
          .expand((targets) => targets)
          .every((target) => detailedMuscleTargetById.containsKey(target.id)),
      isTrue,
    );
  });

  test('every built-in exercise inherits its complete detailed target assignment', () {
    final data = DetailedMuscleData();
    for (final entry in gymmane.kDetailedDefaults.entries) {
      expect(data.targetsFor(entry.key), [for (final target in entry.value) target.id], reason: entry.key);
    }
  });

  test('built-in bench targets are inherited until explicitly overridden', () {
    final data = DetailedMuscleData();
    expect(data.inherits('EIeI8Vf'), isTrue);
    expect(data.targetsFor('EIeI8Vf'), ['muscle:pectoralis-major', 'muscle:triceps-brachii']);
    expect(data.targetsFor('7zdxRTl'), [
      'muscle:vastus-lateralis',
      'muscle:vastus-medialis',
      'muscle:vastus-intermedius',
      'muscle:gluteus-maximus',
    ]);
    for (final id in const [
      'QOA0FD0',
      'uWpxD4v',
      'flutter-kick',
      'lying-leg-raise',
      'l-sit-hold',
      'rNGclsi',
      'bench-leg-raise',
    ]) {
      expect(data.targetsFor(id), ['group:hip-flexors'], reason: id);
    }

    expect(data.targetsFor('ns0SIbU'), [
      'muscle:pectoralis-major-clavicular',
      'muscle:deltoid-anterior',
      'muscle:triceps-brachii',
    ]);
    expect(data.targetsFor('hip-thrust'), ['muscle:gluteus-maximus']);
    expect(data.targetsFor('641mIfk'), [
      'muscle:pectoralis-major-clavicular',
      'muscle:deltoid-anterior',
      'muscle:triceps-brachii',
    ]);

    data.setTargets('EIeI8Vf', ['muscle:pectoralis-major-clavicular']);
    expect(data.inherits('EIeI8Vf'), isFalse);

    final restored = DetailedMuscleData()..load(data.toJson());
    expect(restored.targetsFor('EIeI8Vf'), ['muscle:pectoralis-major-clavicular']);
    restored.setTargets('EIeI8Vf', [], inherit: true);
    expect(restored.inherits('EIeI8Vf'), isTrue);
    expect(restored.targetsFor('EIeI8Vf'), ['muscle:pectoralis-major', 'muscle:triceps-brachii']);
  });

  test('normalization preserves custom labels and removes their deleted assignments', () {
    final data = DetailedMuscleData()
      ..load({
        'assignments': [
          {
            'id': 'EIeI8Vf',
            'targets': ['custom:grip', 'muscle:pectoralis-major'],
          },
        ],
        'labels': [
          {'id': 'custom:grip', 'name': 'Grip'},
        ],
      });

    expect(data.labelFor('custom:grip'), 'Grip');
    expect(data.targetsFor('EIeI8Vf'), ['custom:grip', 'muscle:pectoralis-major']);

    data.load({
      'assignments': [
        {
          'id': 'EIeI8Vf',
          'targets': ['custom:grip'],
        },
      ],
      'deletedLabels': [
        {'id': 'custom:grip'},
      ],
    });
    expect(data.targetsFor('EIeI8Vf'), isEmpty);
  });

  test('pinned detailed filters survive persistence and ignore unknown targets', () {
    final filters = DetailedMuscleFilters()
      ..togglePin('muscle:pectoralis-major')
      ..togglePin('muscle:deltoid-lateral')
      ..togglePin('muscle:unknown');
    final restored = DetailedMuscleFilters()..load(filters.toJson());

    expect(restored.pinned, {'muscle:pectoralis-major', 'muscle:deltoid-lateral'});
    restored.togglePin('muscle:pectoralis-major');
    expect(restored.pinned, {'muscle:deltoid-lateral'});
    restored.load({'pinned': 'invalid'});
    expect(restored.pinned, isEmpty);
  });
}
