import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/app_localizations.dart';

void main() {
  test('every supported locale dispatches to its generated catalog', () {
    const supportedLanguages = [
      'ar',
      'bn',
      'de',
      'en',
      'es',
      'fa',
      'fr',
      'hi',
      'id',
      'it',
      'ja',
      'ko',
      'nl',
      'pl',
      'pt',
      'ru',
      'tr',
      'uk',
      'ur',
      'vi',
      'zh',
    ];

    expect(
      AppLocalizations.supportedLocales
          .map((locale) => locale.languageCode)
          .toSet(),
      supportedLanguages.toSet(),
    );

    for (final language in supportedLanguages) {
      final locale = Locale(language);
      expect(AppLocalizations.delegate.isSupported(locale), isTrue);
      expect(lookupAppLocalizations(locale).localeName, language);
    }

    final traditionalChinese = Locale.fromSubtags(
      languageCode: 'zh',
      scriptCode: 'Hant',
    );
    expect(AppLocalizations.supportedLocales, contains(traditionalChinese));
    expect(AppLocalizations.delegate.isSupported(traditionalChinese), isTrue);
    expect(
      lookupAppLocalizations(traditionalChinese).localeName,
      'zh_Hant',
    );
  });
}