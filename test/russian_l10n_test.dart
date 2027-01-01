
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations_ru.dart';
import 'package:jesselicious/l10n/app_localizations_uk.dart';
import 'package:jesselicious/l10n/l10n.dart';

void main() {
  final ru = AppLocalizationsRu();

  test('Russian plurals handle teens and numbers ending in one', () {
    for (final n in [1, 2, 5, 11, 12, 14, 21, 22, 25, 101, 111]) {
      final one = n % 10 == 1 && n % 100 != 11;
      final few = n % 10 >= 2 && n % 10 <= 4 &&
          (n % 100 < 12 || n % 100 > 14);
      final piece = one ? 'штука' : (few ? 'штуки' : 'штук');
      final day = one ? 'день' : (few ? 'дня' : 'дней');
      final food = one ? 'продукт' : (few ? 'продукта' : 'продуктов');
      final copied = one ? 'Скопирован' : (few ? 'Скопированы' : 'Скопировано');
      expect(ru.portionUnit(n), '$n $piece');
      expect(ru.recipeItems(n), '$n $food');
      expect(ru.copiedMealToast(n), '$copied $n $food');
      expect(ru.photoNextIn(n), 'Следующее фото через $n $day');
      expect(ru.lastDoneAgo(n), '$n $day назад');
      expect(ru.suppEveryN(n), 'Раз в $n $day');
      expect(ru.goalDaysLeft(n), '${one ? 'Остался' : 'Осталось'} $n $day');
      expect(ru.progFails(n), '$n ${one ? 'неудачи' : 'неудач'}');
    }
    expect(ru.lastDoneAgo(0), 'Сделано сегодня');
    expect(ru.inRoutines(21), 'В 21 программе');
    expect(ru.sessionsLogged(22), 'записаны 22 тренировки');
  });

  test('Russian recap plurals use locale forms at boundary counts', () {
    expect(ru.recapWorkouts(1), 'тренировка');
    expect(ru.recapWorkouts(2), 'тренировки');
    expect(ru.recapWorkouts(5), 'тренировок');
    expect(ru.recapWorkouts(21), 'тренировка');
    expect(ru.recapWorkouts(22), 'тренировки');
    expect(ru.recapWorkouts(25), 'тренировок');

    expect(ru.recapDays(1), 'За 1 разный день');
    expect(ru.recapDays(2), 'За 2 разных дня');
    expect(ru.recapDays(5), 'За 5 разных дней');
    expect(ru.recapDays(11), 'За 11 разных дней');
    expect(ru.recapDays(21), 'За 21 разный день');

    expect(ru.recapCars(1, '1'), 'Как поднять 1 машину');
    expect(ru.recapCars(2, '2'), 'Как поднять 2 машины');
    expect(ru.recapCars(5, '5'), 'Как поднять 5 машин');
    expect(ru.recapCardioTime(5, 1), '5 мин за 1 тренировку');
    expect(ru.recapCardioCount(1), '1 кардиотренировка');
    expect(ru.recapFresh(1), 'новое упражнение');
    expect(ru.recapYearAgo(1), 'Год назад: 1 тренировка');
    expect(ru.recapFoodStarDays(1), 'В тарелке 1 день');
    expect(ru.recapFoodTimes(1), '1 день');
    expect(ru.recapCarsText(21, '21'), 'Как поднять 21 машину');
    expect(ru.recapCardioTime(5, 21), '5 мин за 21 тренировку');
    expect(ru.recapCardioCount(21), '21 кардиотренировка');
  });

  test('Ukrainian recency and recap plurals use locale forms at boundaries', () {
    final uk = AppLocalizationsUk();
    expect(uk.lastDoneAgo(0), 'Зроблено сьогодні');
    expect(uk.lastDoneAgo(1), '1 день тому');
    expect(uk.lastDoneAgo(2), '2 дні тому');
    expect(uk.lastDoneAgo(5), '5 днів тому');
    expect(uk.lastDoneAgo(21), '21 день тому');
    expect(uk.trainedAgo(0), 'Сьогодні');
    expect(uk.trainedAgo(1), '1 день тому');
    expect(uk.trainedAgo(21), '21 день тому');

    expect(uk.recapWorkouts(1), 'тренування');
    expect(uk.recapWorkouts(2), 'тренування');
    expect(uk.recapWorkouts(5), 'тренувань');
    expect(uk.recapWorkouts(21), 'тренування');
    expect(uk.recapDays(1), 'За 1 різний день');
    expect(uk.recapDays(2), 'За 2 різні дні');
    expect(uk.recapDays(5), 'За 5 різних днів');
    expect(uk.recapDays(21), 'За 21 різний день');
    expect(uk.recapCarsText(1, '1'), 'Як підняти авто');
    expect(uk.recapCarsText(2, '2'), 'Як підняти 2 авто');
    expect(uk.recapCarsText(21, '21'), 'Як підняти 21 авто');
    expect(uk.recapCardioTime(5, 1), '5 хв за 1 тренування');
    expect(uk.recapCardioCount(1), '1 кардіотренування');
    expect(uk.recapCardioTime(5, 21), '5 хв за 21 тренування');
    expect(uk.recapCardioCount(21), '21 кардіотренування');
    expect(uk.recapFoodStarDays(1), 'У тарілці 1 день');
    expect(uk.recapFoodTimes(1), '1 день');
    expect(uk.recapFresh(1), 'нова вправа');
    expect(uk.recapYearAgo(1), 'Рік тому: 1 тренування');
    expect(uk.webPhoneDevices(0), 'Жоден телефон ще не синхронізувався');
    expect(uk.webPhoneDevices(1), 'Синхронізовано 1 телефон');
    expect(uk.webPhoneDevices(2), 'Синхронізовано 2 телефони');
    expect(uk.webPhoneDevices(5), 'Синхронізовано 5 телефонів');
    expect(uk.webPhoneDevices(21), 'Синхронізовано 21 телефон');
    expect(uk.ramadanFasted(1), '1 період посту');
    expect(uk.ramadanFasted(2), '2 періоди посту');
    expect(uk.ramadanFasted(5), '5 періодів посту');
    expect(uk.ramadanFasted(21), '21 період посту');
    expect(uk.suppDaysN(1), '1 день');
    expect(uk.suppDaysN(2), '2 дні');
    expect(uk.suppDaysN(5), '5 днів');
    expect(uk.suppDaysN(21), '21 день');
  });

  test('Russian meal plans and supplements no longer fall back to English', () {
    expect(ru.mealPlansTitle, 'Планы питания');
    expect(ru.planImported(21), 'Импортирован 21 план');
    expect(ru.planImported(22), 'Импортированы 22 плана');
    expect(ru.planImported(25), 'Импортировано 25 планов');
    expect(ru.planLogged(21), 'Записан 21 продукт');
    expect(ru.savedMealsCount(21), '21 приём пищи');
    expect(ru.suppTakenOf(2, 3), 'Принято: 2 из 3');
    expect(ru.suppDoseHint, '5 г, 2 капсулы…');
  });

  test('Ukrainian keeps Jesselicious scanner privacy copy', () {
    final uk = AppLocalizationsUk();
    expect(uk.nutritionAboutScanTitle, 'Сканування — на твій вибір');
    expect(uk.nutritionAboutScan, contains('Open Food Facts'));
    expect(uk.nutritionAboutScan, contains('окремої згоди'));
  });

  test('Russian keeps Jesselicious scanner privacy and profile copy', () {
    expect(ru.nutritionAboutScanTitle, 'Сканирование — на твой выбор');
    expect(ru.nutritionAboutScan, contains('Open Food Facts'));
    expect(ru.nutritionAboutScan, contains('отдельное согласие'));
    expect(
      ru.planBody('Женщина', 30, '170 см', '70 кг', 'Женщина'),
      'Женщина, 30 лет, рост 170 см, вес 70 кг.',
    );
  });

  test('corrected advice and terminology retain the intended meaning', () {
    expect(ru.progAmrapHint, contains('прибавка к весу удвоится'));
    expect(ru.addBurnedHint, contains('уже учитывает обычную активность'));
    expect(ru.addBurnedHint, contains('только при сидячем уровне активности'));
    expect(ru.importUnknownFormat, contains('столбцы с датой'));
    expect(ru.planDeleteBody, 'Записи за прошлые дни останутся без изменений.');
    expect(ru.shareRoutine, 'Поделиться программой');
    expect(ru.routineCount(21), '21 программа');
    expect(ru.setTypeRestPause, 'Отдых-пауза');
    expect(ru.mineOnly, 'Созданные тобой');
  });
}
