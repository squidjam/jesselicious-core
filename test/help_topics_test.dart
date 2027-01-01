import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/screens/help_topics.dart';
import 'package:jesselicious/screens/settings_screen.dart';

void main() {
  test('weekly-goal streak help is searchable and links to its setting', () {
    setAppLanguage('en');
    final topic = helpTopics().singleWhere((topic) => topic.id == 'streak');

    expect(topic.question, t.helpStreakQ);
    expect(topic.answer, t.helpStreakA(SettingsScreen.sectionTitleOf('general'), t.streakByGoalSetting));
    expect(topic.section, 'general');
    expect(topic.row, t.streakByGoalSetting);
    expect(topic.leads, isTrue);
    expect(topic.matches('weekly plan'), isTrue);
    expect(topic.matches('only your weekly goal'), isTrue);
    expect(kHelpCommon, contains('streak'));
  });
}
