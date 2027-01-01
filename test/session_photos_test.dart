import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/screens/session_photos.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/file_thumb.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    setAppLanguage('en');
  });

  tearDown(() {
    fit.moments.clear();
    fit.persistNow();
  });

  testWidgets('empty session photos provide the add affordance and hint', (tester) async {
    final session = LoggedSession(DateTime(2026, 12, 29), 0, const []);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: SessionPhotos(session)),
      ),
    );

    expect(find.text(t.sessionPhotosAdd), findsOneWidget);
    expect(find.text(t.sessionPhotosHint), findsOneWidget);
  });

  testWidgets('session photos show their count when photos are present', (tester) async {
    final session = LoggedSession(DateTime(2026, 12, 29), 0, const []);
    fit.moments.add(Moment(session.date, 'missing-photo.jpg'));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: SessionPhotos(session)),
      ),
    );

    expect(find.text('1'), findsOneWidget);
    expect(find.byType(FileThumb), findsNothing);
  });
}