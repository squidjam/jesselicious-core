import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';
import '../widgets/glass.dart';
import '../widgets/ui_kit.dart';

void showFoodPrivacyExplainer(BuildContext context) {
  final gc = context.gc;
  showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheet) => Container(
      padding: sheetPad(sheet),
      decoration: sheetDecoration(gc),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            const SizedBox(height: 16),
            SheetTitle(t.foodPrivacySheetTitle, subtitle: t.foodPrivacySheetSubtitle),
            const SizedBox(height: 18),
            _block(
              gc,
              PhosphorIconsRegular.barcode,
              t.foodPrivacyBarcodeTitle,
              t.foodPrivacyBarcodeBody,
              t.foodPrivacyBarcodeFooter,
            ),
            const SizedBox(height: 12),
            _block(
              gc,
              PhosphorIconsRegular.image,
              t.foodPrivacyImageTitle,
              t.foodPrivacyImageBody,
              t.foodPrivacyImageFooter,
            ),
            const SizedBox(height: 12),
            _block(
              gc,
              PhosphorIconsRegular.trash,
              t.foodPrivacyRetentionTitle,
              t.foodPrivacyRetentionBody,
              t.foodPrivacyRetentionFooter,
            ),
            const SizedBox(height: 14),
            Text(
              t.foodPrivacyRevenueNote,
              textAlign: TextAlign.center,
              style: AppTheme.f(11.5, color: gc.textTertiary, height: 1.4),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _block(GymColors gc, IconData icon, String title, String body, String footer) => SoftCard(
  radius: 18,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(icon, color: gc.teal, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Text(body, style: AppTheme.f(12.5, color: gc.textSecondary, height: 1.45)),
      const SizedBox(height: 8),
      Text(footer, style: AppTheme.f(11.5, color: gc.textTertiary, height: 1.4)),
    ],
  ),
);
