import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart' as day_clock;
import 'package:jesselicious/models/note.dart';
import 'package:jesselicious/screens/exercise_detail_screen.dart';
import 'package:jesselicious/screens/notes_screen.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/note_kit.dart';
import 'package:jesselicious/widgets/ui_kit.dart';
import 'package:jesselicious/widgets/workout_notes.dart';

Widget _host(Widget Function() screen) => MaterialApp(
  theme: AppTheme.dark,
  home: AnimatedBuilder(
    animation: fit,
    builder: (_, _) => Scaffold(body: screen()),
  ),
);

const _exId = 'barbell-bench-press';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late String exId;

  Future<void> tapVisible(WidgetTester tester, Finder f) async {
    await tester.pumpAndSettle();
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  setUp(() {
    setAppLanguage('en');
    exId = fit.allExercises.any((e) => e.id == _exId) ? _exId : fit.allExercises.first.id;
    fit.repHold.clear();
    fit.notes.clear();
    fit.noteScope = '';
    fit.noteFilter = null;
    fit.openExercise(exId);
  });

  tearDown(() {
    fit.repHold.clear();
    fit.notes.clear();
    fit.persistNow();
  });

  void addNotes(int n, {NoteKind kind = NoteKind.note, String? on}) {
    for (int i = 1; i <= n; i++) {
      fit.saveNote(
        exerciseId: on ?? exId,
        date: DateTime.now().subtract(Duration(days: n - i)),
        kind: kind,
        text: 'nota $i',
      );
    }
    fit.persistNow();
  }

  testWidgets('the exercise sheet counts its notes instead of piling them up', (tester) async {
    addNotes(3);
    await tester.pumpWidget(_host(ExerciseDetailScreen.new));

    expect(find.text(t.noteCount(3)), findsOneWidget);
    expect(find.text('nota 3'), findsNothing);
    expect(find.text('nota 1'), findsNothing);
    expect(find.text(t.noteNoneForExercise), findsNothing);
  });

  testWidgets('a weighted exercise can configure a hold after each rep', (tester) async {
    await tester.pumpWidget(_host(ExerciseDetailScreen.new));
    await tapVisible(tester, find.text(t.exerciseSettings).first);

    expect(find.text(t.repHold), findsOneWidget);
    expect(fit.repHoldFor(exId), 0);
    final row = find.ancestor(of: find.text(t.repHold), matching: find.byType(Row)).first;
    await tester.tap(find.descendant(of: row, matching: find.text('+')));
    await tester.pumpAndSettle();

    expect(fit.repHoldFor(exId), 2);
  });

  testWidgets('with none written the sheet says so instead of showing an empty list', (tester) async {
    await tester.pumpWidget(_host(ExerciseDetailScreen.new));
    expect(find.text(t.noteNoneForExercise), findsOneWidget);
  });

  testWidgets('the notes button opens the list of that exercise', (tester) async {
    addNotes(10);
    await tester.pumpWidget(_host(ExerciseDetailScreen.new));

    expect(find.text('nota 10'), findsNothing);

    await tapVisible(tester, find.text(titleCase(t.notes)));
    expect(fit.route, 'notes');
    expect(fit.noteScope, exId);
    expect(fit.notesAllView, isTrue);
  });

  testWidgets('the journal scoped to one exercise leaves the rest out', (tester) async {
    final other = fit.allExercises.firstWhere((e) => e.id != exId).id;
    addNotes(2);
    fit.saveNote(exerciseId: other, date: DateTime.now(), kind: NoteKind.note, text: 'de otro sitio');
    fit.persistNow();

    fit.goNotes(exerciseId: exId, all: true);
    await tester.pumpWidget(_host(NotesScreen.new));

    expect(find.text('nota 1'), findsOneWidget);
    expect(find.text('de otro sitio'), findsNothing);
  });

  testWidgets('the kind filter narrows the journal down', (tester) async {
    addNotes(2);
    fit.saveNote(exerciseId: exId, date: DateTime.now(), kind: NoteKind.pain, text: 'me tira el hombro');
    fit.persistNow();

    fit.goNotes(all: true);
    await tester.pumpWidget(_host(NotesScreen.new));
    expect(find.text('nota 1'), findsOneWidget);

    await tapVisible(tester, find.textContaining(noteKindLabel(NoteKind.pain)).first);
    expect(find.text('me tira el hombro'), findsOneWidget);
    expect(find.text('nota 1'), findsNothing);
  });

  test('deleting hits the note you pointed at, not another one', () {
    addNotes(5);
    final newest = fit.notesFor(exId).first;
    expect(newest.text, 'nota 5');

    fit.deleteNote(newest.id);
    expect(fit.notesFor(exId).map((n) => n.text), isNot(contains('nota 5')));
    expect(fit.notesFor(exId).first.text, 'nota 4');
  });

  test('editing a note keeps its place instead of adding a second one', () {
    addNotes(1);
    final note = fit.notes.single;
    fit.saveNote(id: note.id, exerciseId: exId, date: note.date, kind: NoteKind.plan, text: 'subir a 82.5');

    expect(fit.notes, hasLength(1));
    expect(fit.notes.single.kind, NoteKind.plan);
    expect(fit.notes.single.text, 'subir a 82.5');
  });

  test('an empty note is not worth saving', () {
    fit.saveNote(exerciseId: exId, date: DateTime.now(), kind: NoteKind.note, text: '   ');
    expect(fit.notes, isEmpty);
  });

  test('workout note timing follows the configured logical day', () {
    day_clock.dayCutoffHour = 6;
    addTearDown(() => day_clock.dayCutoffHour = 0);
    final note = GymNote(
      id: 'plan',
      exerciseId: exId,
      date: DateTime(2026, 2, 28),
      kind: NoteKind.plan,
      text: 'Next session',
      createdAt: DateTime(2026, 2, 28),
    );

    expect(workoutNoteTimingLabel(note, DateTime(2026, 3, 1, 1)), t.workoutNoteNext);
    expect(
      workoutNoteTimingLabel(note, DateTime(2026, 3, 1, 6)),
      t.workoutNoteFromLast(t.shortDate(note.date)),
    );
    expect(workoutNoteTimingLabel(note.copyWith(pinned: true), DateTime(2026, 3, 1, 6)),
        t.workoutNoteEvery);
  });

  test('the title is the first line and the body the rest', () {
    fit.saveNote(
      exerciseId: exId,
      date: DateTime.now(),
      kind: NoteKind.note,
      text: 'Codos dentro\ny bajar despacio',
    );
    final n = fit.notes.single;
    expect(n.title, 'Codos dentro');
    expect(n.body, 'y bajar despacio');
  });

  test('notes with no exercise live in the journal all the same', () {
    fit.saveNote(exerciseId: '', date: DateTime.now(), kind: NoteKind.done, text: 'peso a 74 kg');
    expect(fit.notes.single.isGeneral, true);
    expect(fit.notesFor(exId), isEmpty);
    fit.noteScope = '';
    expect(fit.notesInScope, hasLength(1));
  });

  test('una carpeta agrupa sus notas y al borrarla las notas se quedan', () {
    fit.noteFolders.clear();
    final a = fit.addNoteFolder('Técnica', 1);
    final b = fit.addNoteFolder('Lesiones', 2);
    expect(a, isNot(b));
    fit.saveNote(exerciseId: '', date: DateTime.now(), kind: NoteKind.note, text: 'Codos pegados', folder: a);
    fit.saveNote(exerciseId: '', date: DateTime.now(), kind: NoteKind.pain, text: 'Rodilla');
    expect(fit.notesInFolder(a).map((n) => n.text), ['Codos pegados']);
    fit.openNoteFolder(a);
    expect(fit.notesInScope, hasLength(1));
    fit.backFromNotes();
    expect(fit.noteFolderScope, '');
    fit.deleteNoteFolder(a);
    expect(fit.noteFolders.map((f) => f.id), [b]);
    expect(fit.notes, hasLength(2));
    expect(fit.notes.every((n) => n.folder.isEmpty), isTrue);
  });

  test('note links survive JSON and reject bad addresses', () {
    final note = GymNote(
      id: 'n1',
      exerciseId: '',
      date: DateTime(2026, 11, 9),
      kind: NoteKind.note,
      text: 'Programa',
      createdAt: DateTime(2026, 11, 9),
      links: const [NoteLink(name: 'Vídeo', url: 'https://example.com/a?b=1')],
    );
    final back = GymNote.fromJson(note.toJson());
    expect(back.links.single.name, 'Vídeo');
    expect(back.links.single.url, 'https://example.com/a?b=1');
    expect(GymNote.fromJson({...note.toJson()}..remove('l')).links, isEmpty);
    expect(NoteLink.parse('example.com/x')?.toString(), 'https://example.com/x');
    expect(NoteLink.parse('javascript:alert(1)'), isNull);
    expect(NoteLink.parse('ftp://example.com'), isNull);
    expect(NoteLink.parse('hola mundo'), isNull);
    expect(NoteLink.parse('  '), isNull);
  });
}
