import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/exercise_catalog.dart';
import 'package:jesselicious/l10n/catalog_es.dart';
import 'package:jesselicious/l10n/catalog_it.dart';
import 'package:jesselicious/l10n/catalog_pt.dart';
import 'package:jesselicious/l10n/catalog_ru.dart';
import 'package:jesselicious/l10n/catalog_uk.dart';
import 'package:jesselicious/l10n/catalog_vi.dart';
import 'package:jesselicious/l10n/catalog_zh.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/exercise.dart';
import 'package:path_drawing/path_drawing.dart';

void main() {
  test('every exercise points at art that exists and can be drawn', () {
    final broken = <String>[];
    for (final e in kExercises) {
      if (e.art.isEmpty) continue;
      final file = File('assets/art/${e.art}.txt');
      if (!file.existsSync()) {
        broken.add('${e.name}: falta assets/art/${e.art}.txt');
        continue;
      }
      final frames = file.readAsLinesSync().where((l) => l.trim().isNotEmpty).toList();
      if (frames.length < 2 || frames.length > 3)
        broken.add('${e.name}: ${frames.length} frames, esperaba 2 o 3');
      for (final d in frames) {
        try {
          parseSvgPathData(d);
        } catch (err) {
          broken.add('${e.name}: frame ilegible ($err)');
        }
      }
    }
    expect(broken, isEmpty);
  });

  test('almost every exercise ships an illustration', () {
    final sinArte = kExercises.where((e) => e.art.isEmpty).map((e) => e.name).toList();
    expect(
      sinArte.length,
      lessThan(kExercises.length ~/ 20),
      reason: 'demasiados ejercicios sin ilustración: $sinArte',
    );
  });

  test('no orphan art sitting unused in assets', () {
    final referenced = kExercises.map((e) => e.art).where((a) => a.isNotEmpty).toSet();
    final onDisk = Directory('assets/art')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.endsWith('.txt'))
        .map((n) => n.substring(0, n.length - 4))
        .toSet();
    expect(onDisk.difference(referenced), {'dip'});
    expect(referenced.difference(onDisk), isEmpty);
  });

  test('legacy exercise art remains available after a saved-exercise round trip', () {
    final legacy = Exercise.fromJson({
      'id': 'legacy-dip',
      'n': 'Dip',
      'p': 'triceps',
      'e': 'Bodyweight',
      'd': 'Beginner',
      'ar': 'dip',
    });
    final restored = Exercise.fromJson(legacy.toJson());

    expect(restored.art, 'dip');
    expect(File('assets/art/${restored.art}.txt').existsSync(), isTrue);
  });

  test('ids and names are unique', () {
    final ids = kExercises.map((e) => e.id).toList();
    expect(ids.toSet().length, ids.length, reason: 'ids duplicados');

    final names = kExercises.map((e) => e.name.trim().toLowerCase()).toList();
    expect(names.toSet().length, names.length, reason: 'nombres duplicados');
  });

  test('every exercise has a real muscle, equipment and difficulty', () {
    final muscles = kMuscles.map((m) => m.id).toSet();
    final bad = <String>[];
    for (final e in kExercises) {
      if (!muscles.contains(e.primary)) bad.add('${e.name}: primary "${e.primary}"');
      for (final s in e.secondary) {
        if (!muscles.contains(s)) bad.add('${e.name}: secondary "$s"');
      }
      if (!kEquipment.contains(e.equipment)) bad.add('${e.name}: equipment "${e.equipment}"');
      if (!kDifficulties.contains(e.difficulty)) bad.add('${e.name}: difficulty "${e.difficulty}"');
    }
    expect(bad, isEmpty);
  });

  test('an exercise never lists its primary muscle as secondary too', () {
    final bad = kExercises.where((e) => e.secondary.contains(e.primary)).map((e) => e.name);
    expect(bad, isEmpty);
  });

  test('every exercise explains how to do it', () {
    final bare = kExercises.where((e) => e.steps.length < 3).map((e) => e.name);
    expect(bare, isEmpty);
  });

  test('exercise catalog instructions stay associated with their movement', () {
    addTearDown(() => setAppLanguage('en'));

    void expectInstructions(String language, String exerciseId, List<String> expected, List<String> wrong) {
      setAppLanguage(language);
      final steps = t.catalogSteps(exerciseId, const []).join(' ').toLowerCase();
      for (final phrase in expected) {
        expect(steps, contains(phrase), reason: '$language/$exerciseId');
      }
      for (final phrase in wrong) {
        expect(steps, isNot(contains(phrase)), reason: '$language/$exerciseId');
      }
    }

    expectInstructions('es', 'bZq4bwK', ['cinturón de lastre', 'barras paralelas'], ['banco', 'silla']);
    expectInstructions('it', 'bZq4bwK', ['zavorra', 'parallele'], ['panca', 'sedia']);
    expectInstructions('pt', 'bZq4bwK', ['cinto de lastro', 'barras paralelas'], ['banco', 'cadeira']);
    expectInstructions('vi', 'bZq4bwK', ['đai xà kép', 'hai thanh xà kép'], ['ghế']);
    expectInstructions('es', '7xeukSt', ['barras paralelas', 'escápulas'], ['inclínate hacia delante']);
    expectInstructions('it', '7xeukSt', ['parallele', 'scapole'], ['piegati in avanti']);
    expectInstructions('pt', '7xeukSt', ['barras paralelas', 'escápulas'], ['incline o tronco à frente']);

    setAppLanguage('zh');
    expect(t.catalogName('7xeukSt', ''), '双杠肩胛屈伸');
    expectInstructions('zh', 'bZq4bwK', ['负重腰带', '双杠', '大臂与地面平行'], ['平凳', '凳面']);
    expectInstructions('zh', '7xeukSt', ['双肘完全伸直', '肩胛骨自然耸起靠近双耳'], ['俯身', '铅笔']);
  });

  test('localized exercise maps do not reference unknown catalog IDs', () {
    final exerciseIds = kExercises.map((exercise) => exercise.id).toSet();
    final localizedMapKeys = <Iterable<String>>[
      kExerciseNameEs.keys,
      kExerciseStepsEs.keys,
      kExerciseNameIt.keys,
      kExerciseStepsIt.keys,
      kExerciseNamePt.keys,
      kExerciseStepsPt.keys,
      kExerciseNameRu.keys,
      kExerciseStepsRu.keys,
      kExerciseNameUk.keys,
      kExerciseStepsUk.keys,
      kExerciseStepsVi.keys,
      kExerciseNameZh.keys,
      kExerciseStepsZh.keys,
    ];
    for (final keys in localizedMapKeys) {
      expect(keys.where((id) => !exerciseIds.contains(id)), isEmpty);
    }
  });

  test('Russian and Ukrainian exercise catalogs resolve localized names and steps', () {
    addTearDown(() => setAppLanguage('en'));

    final exerciseIds = kExercises.map((exercise) => exercise.id).toSet();
    expect(kExerciseNameRu.keys.toSet(), exerciseIds);
    expect(kExerciseStepsRu.keys.toSet(), exerciseIds);
    expect(kExerciseNameUk.keys.toSet(), exerciseIds);
    expect(kExerciseStepsUk.keys.toSet(), exerciseIds);

    final scripts = {'ru': RegExp(r'[А-Яа-яЁё]'), 'uk': RegExp(r'[А-Яа-яЁёІіЇїЄєҐґ]')};
    for (final entry in scripts.entries) {
      setAppLanguage(entry.key);
      for (final exercise in kExercises) {
        final name = t.catalogName(exercise.id, exercise.name);
        expect(name, matches(entry.value), reason: '${entry.key}/${exercise.id} name');

        final steps = t.catalogSteps(exercise.id, exercise.steps);
        expect(steps, hasLength(exercise.steps.length), reason: '${entry.key}/${exercise.id} steps');
        for (final step in steps) {
          expect(step, matches(entry.value), reason: '${entry.key}/${exercise.id} step');
        }
      }

      expect(t.catalogName('custom-exercise', 'Мой собственный жим'), 'Мой собственный жим');
      expect(t.catalogSteps('custom-exercise', ['Моя подсказка']), ['Моя подсказка']);
    }

    void expectMovement(String language, String exerciseId, List<String> expected, List<String> wrong) {
      setAppLanguage(language);
      final exercise = kExercises.firstWhere((item) => item.id == exerciseId);
      final localized = [
        t.catalogName(exerciseId, exercise.name),
        ...t.catalogSteps(exerciseId, exercise.steps),
      ].join(' ').toLowerCase();
      for (final phrase in expected) {
        expect(localized, contains(phrase), reason: '$language/$exerciseId');
      }
      for (final phrase in wrong) {
        expect(localized, isNot(contains(phrase)), reason: '$language/$exerciseId');
      }
    }

    expectMovement('ru', 'bZq4bwK', ['брусь', 'отягощ'], ['скамь', 'стул']);
    expectMovement('ru', '7xeukSt', ['брусь', 'лопат'], ['наклон', 'карандаш']);
    expectMovement('uk', 'bZq4bwK', ['брус', 'навантаж'], ['лавк', 'стільц']);
    expectMovement('uk', '7xeukSt', ['брус', 'лопат'], ['нахилися вперед', 'олівець']);

    setAppLanguage('en');
    final sample = kExercises.first;
    expect(t.catalogName(sample.id, sample.name), sample.name);
    expect(t.catalogSteps(sample.id, sample.steps), sample.steps);
  });

  test('voice exercise names follow the selected voice language', () {
    addTearDown(() {
      voiceLanguage = null;
      setAppLanguage('en');
    });
    setAppLanguage('en');

    const id = '7xeukSt';
    const fallback = 'Scapular dip';
    voiceLanguage = 'ru';
    expect(voiceCode, 'ru');
    expect(voiceCatalogName(id, fallback), kExerciseNameRu[id]);
    expect(t.catalogName(id, fallback), fallback);

    voiceLanguage = 'uk';
    expect(voiceCode, 'uk');
    expect(voiceCatalogName(id, fallback), kExerciseNameUk[id]);
    expect(t.catalogName(id, fallback), fallback);

    voiceLanguage = null;
    expect(voiceCode, 'en');
    expect(voiceCatalogName(id, fallback), fallback);
  });

  test('steps are real instructions, not filler', () {
    final bad = <String>[];
    for (final e in kExercises) {
      for (final s in e.steps) {
        if (s.trim().split(' ').length < 4) bad.add('${e.name}: "$s" (too short)');
        if (!s.trim().endsWith('.')) bad.add('${e.name}: "$s" (unfinished)');
      }
    }
    expect(bad, isEmpty);
  });

  test('names carry no leftovers from the source dataset', () {
    final leaked = kExercises
        .where((e) => RegExp(r'\((male|female)\)', caseSensitive: false).hasMatch(e.name))
        .map((e) => e.name);
    expect(leaked, isEmpty);
  });

  test('an exercise is never just named after a muscle', () {
    final labels = kMuscles.map((m) => m.label.toLowerCase()).toSet();
    final lazy = kExercises.where((e) => labels.contains(e.name.trim().toLowerCase())).map((e) => e.name);
    expect(lazy, isEmpty, reason: 'un músculo no es un ejercicio');
  });

  test('every muscle on the body map leads somewhere', () {
    for (final m in kMuscles) {
      final n = kExercises.where((e) => e.primary == m.id || e.secondary.contains(m.id)).length;
      expect(n, greaterThan(0), reason: '${m.label} no tiene ningún ejercicio');
    }
  });

  test('every muscle maps to a real group and family', () {
    for (final m in kMuscles) {
      expect(muscleGroup(m.id), isNotEmpty);
      expect(const ['push', 'pull', 'legs', 'core'], contains(muscleFamily(m.id)));
    }
  });
}
