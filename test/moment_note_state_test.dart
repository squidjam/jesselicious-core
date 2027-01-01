import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.moments.clear();
  });

  tearDown(() {
    fit.moments.clear();
    fit.persistNow();
  });

  test('moment notes can be read, edited, cleared, and serialized', () {
    const file = 'moments/one.jpg';
    final date = DateTime(2026, 12, 29);
    fit.moments.add(Moment(date, file));
    var notifications = 0;
    void listener() => notifications++;
    fit.addListener(listener);
    addTearDown(() => fit.removeListener(listener));

    expect(fit.noteOf(file), '');
    expect(fit.noteOf('missing.jpg'), '');

    fit.setMomentNote(file, '  A caption  ');
    expect(fit.noteOf(file), 'A caption');
    expect(notifications, 1);
    expect((fit.toJson()['moments'] as List).single, {
      'd': date.toIso8601String(),
      'f': file,
      'n': 'A caption',
    });

    fit.setMomentNote(file, 'A caption');
    fit.setMomentNote('missing.jpg', 'ignored');
    expect(notifications, 1);

    fit.setMomentNote(file, '  ');
    expect(fit.noteOf(file), '');
    expect(notifications, 2);
    expect((fit.toJson()['moments'] as List).single, {
      'd': date.toIso8601String(),
      'f': file,
    });
  });
}