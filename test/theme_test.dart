import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('light theme belongs to the same family as dark', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      fit.resetAllData();
      fit.onboarded = true;
      setAppLanguage('en');
    });

    double lin(double c) => c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
    double lum(Color c) => 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b);
    double contrast(Color a, Color b) {
      final la = lum(a), lb = lum(b);
      return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
    }

    test('light neutrals use crisp paper, lavender tint, and ink outline', () {
      expect(GymColors.light.bg, const Color(0xFFFFFDF7));
      expect(GymColors.light.bgRaised, const Color(0xFFFFFFFF));
      expect(GymColors.light.bgRaised2, const Color(0xFFF3EEF8));
      expect(GymColors.light.border, const Color(0xFF141414));
      expect(GymColors.light.cardBorderWidth, 2);
      expect(GymColors.light.cardShadowOffset, const Offset(4, 4));
      expect(GymColors.light.cardShadowBlur, 0);
    });

    test('every text colour on light is actually readable', () {
      final bg = GymColors.light.bg;
      expect(contrast(bg, GymColors.light.text), greaterThan(7), reason: 'principal, AAA');
      expect(contrast(bg, GymColors.light.textSecondary), greaterThan(4.5), reason: 'secundario, AA');

      expect(contrast(bg, GymColors.light.textTertiary), greaterThan(3), reason: 'terciario');
    });

    test('the light accent reads on bone', () {
      expect(contrast(GymColors.light.bg, GymColors.light.teal), greaterThanOrEqualTo(4.5));
    });

    test('Material roles use the Jesselicious semantic palette', () {
      expect(AppTheme.light.colorScheme.primary, GymColors.light.magenta);
      expect(AppTheme.light.colorScheme.secondary, GymColors.light.teal);
      expect(AppTheme.dark.colorScheme.primary, GymColors.dark.magenta);
      expect(AppTheme.amoled.colorScheme.primary, GymColors.amoled.magenta);
      expect(
        contrast(GymColors.light.marigold, GymColors.light.onMarigold),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(GymColors.light.teal, GymColors.light.onTeal),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(GymColors.dark.teal, GymColors.dark.onTeal),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('dark text stays readable too', () {
      final bg = GymColors.dark.bg;
      expect(contrast(bg, GymColors.dark.text), greaterThan(7));
      expect(contrast(bg, GymColors.dark.textSecondary), greaterThan(4.5));
    });

    test('action colour keeps AA contrast in light and dark', () {
      expect(contrast(GymColors.dark.magenta, GymColors.dark.onMagenta), greaterThanOrEqualTo(4.5));
      expect(contrast(GymColors.light.magenta, GymColors.light.onMagenta), greaterThanOrEqualTo(4.5));
    });
  });
}
