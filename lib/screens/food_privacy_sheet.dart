import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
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
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SheetHandle(),
          const SizedBox(height: 16),
          const SheetTitle('Food lookup and privacy',
              subtitle: 'Choose each online feature separately. Jesselicious stays usable offline.'),
          const SizedBox(height: 18),
          _block(gc, PhosphorIconsRegular.barcode, 'Barcode lookup',
              'When enabled, the barcode and your app language are sent to Open Food Facts to find public product nutrition data. Camera frames, health data, profile details, and the rest of your history are not sent.',
              'Without this option, you can still use the camera and manual entry with locally stored history.'),
          const SizedBox(height: 12),
          _block(gc, PhosphorIconsRegular.image, 'Product images',
              'When separately enabled, Jesselicious follows the product image address supplied by Open Food Facts and downloads a small front image. That image host can observe your IP address and that a product image was requested.',
              'Images stay only in this app’s private cache. They do not enter Photos and no storage permission is requested.'),
          const SizedBox(height: 12),
          _block(gc, PhosphorIconsRegular.trash, 'Retention and removal',
              'Lookup history is kept locally. Clearing scanner history also deletes cached product images. Turning product images off prevents future downloads and clears the app-private image cache.',
              'The operating system may clear private cache files automatically to recover space.'),
          const SizedBox(height: 14),
          Text('No revenue or affiliate link is involved. Online lookup can stay enabled while product images remain disabled.',
              textAlign: TextAlign.center,
              style: AppTheme.f(11.5, color: gc.textTertiary, height: 1.4)),
        ]),
      ),
    ),
  );
}

Widget _block(GymColors gc, IconData icon, String title, String body, String footer) => SoftCard(
      radius: 18,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: gc.teal, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text))),
        ]),
        const SizedBox(height: 10),
        Text(body, style: AppTheme.f(12.5, color: gc.textSecondary, height: 1.45)),
        const SizedBox(height: 8),
        Text(footer, style: AppTheme.f(11.5, color: gc.textTertiary, height: 1.4)),
      ]),
    );
