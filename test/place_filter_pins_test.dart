import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.places.clear();
    fit.activePlaceId = '';
    fit.exPins.clear();
    fit.exNoGearOnly = false;
    fit.exMineOnly = false;
    fit.exInRoutinesOnly = false;
    fit.clearExFilters();
  });

  tearDown(() {
    fit.exPins.clear();
    fit.places.clear();
    fit.activePlaceId = '';
    fit.persistNow();
  });

  test('pin toggles preserve order and remove an existing pin', () {
    fit.togglePinFilter('kind:strength');
    fit.togglePinFilter('equip:Barbell');
    fit.togglePinFilter('kind:strength');

    expect(fit.exPins, ['equip:Barbell']);
    expect(fit.isFilterPinned('equip:Barbell'), isTrue);
    expect(fit.isFilterPinned('kind:strength'), isFalse);
    expect(fit.toJson()['exPins'], ['equip:Barbell']);
  });

  test('filter actions and active-state lookup share the same keys', () {
    fit.toggleFilter('kind:strength');
    fit.toggleFilter('equip:Barbell');
    fit.toggleFilter('level:beginner');
    fit.toggleFilter('nogear');
    fit.toggleFilter('mine');
    fit.toggleFilter('routines');
    fit.toggleFilter('archived');
    final placeId = fit.addPlace('Home');
    fit.toggleFilter('place:$placeId');

    expect(fit.filterOn('kind:strength'), isTrue);
    expect(fit.filterOn('equip:Barbell'), isFalse);
    expect(fit.filterOn('level:beginner'), isTrue);
    expect(fit.filterOn('nogear'), isTrue);
    expect(fit.filterOn('mine'), isTrue);
    expect(fit.filterOn('routines'), isTrue);
    expect(fit.filterOn('archived'), isTrue);
    expect(fit.filterOn('place:$placeId'), isTrue);
  });

  test('shown pins hide unavailable filters without discarding them', () {
    final placeId = fit.addPlace('Home');
    fit.exPins.addAll(['mine', 'routines', 'archived', 'place:missing', 'kind:strength', 'place:$placeId']);

    expect(fit.shownPins, ['kind:strength', 'place:$placeId']);

    fit.toggleFilter('mine');
    fit.toggleFilter('routines');
    fit.toggleFilter('archived');
    fit.toggleFilter('place:$placeId');

    expect(fit.shownPins, ['mine', 'routines', 'archived', 'kind:strength', 'place:$placeId']);
    expect(fit.exPins, ['mine', 'routines', 'archived', 'place:missing', 'kind:strength', 'place:$placeId']);
  });

  test('pins survive the normal store save and load path', () {
    fit.togglePinFilter('kind:strength');
    fit.togglePinFilter('mine');
    fit.persistNow();
    fit.exPins.clear();

    fit.loadFromStore();

    expect(fit.exPins, ['kind:strength', 'mine']);
  });

  test('backup restores pin order and retains unavailable filters', () {
    fit.togglePinFilter('routines');
    fit.togglePinFilter('place:missing');
    fit.togglePinFilter('kind:cardio');
    final backup = jsonDecode(jsonEncode(fit.toJson())) as Map<String, dynamic>;
    fit.exPins.clear();

    fit.applyBackup(backup);

    expect(fit.exPins, ['routines', 'place:missing', 'kind:cardio']);
    expect(fit.shownPins, ['kind:cardio']);
  });

  test('older backups without filter pins preserve current pins', () {
    fit.togglePinFilter('kind:strength');
    final backup = jsonDecode(jsonEncode(fit.toJson())) as Map<String, dynamic>;
    backup.remove('exPins');

    fit.applyBackup(backup);

    expect(fit.exPins, ['kind:strength']);
  });
}
