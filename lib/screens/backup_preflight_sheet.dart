import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../services/backup_zip.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import '../widgets/ui_kit.dart';

Future<bool> showBackupPreflight(
  BuildContext context,
  BackupPreflight preflight,
) async =>
    await showAppSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheet) => _BackupPreflightSheet(preflight: preflight),
    ) ??
    false;

class _BackupPreflightSheet extends StatelessWidget {
  const _BackupPreflightSheet({required this.preflight});

  final BackupPreflight preflight;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    String count(int? value) => value?.toString() ?? t.backupPreflightUnknown;
    return Container(
      padding: sheetPad(context),
      decoration: sheetDecoration(gc),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          const SizedBox(height: 16),
          SheetTitle(
            preflight.safe
                ? t.backupPreflightTitle
                : t.backupPreflightInvalidTitle,
            subtitle: preflight.safe
                ? t.backupPreflightSubtitle
                : t.backupPreflightInvalidSubtitle,
          ),
          const SizedBox(height: 18),
          SoftCard(
            radius: 18,
            child: Column(
              children: [
                _row(
                  context,
                  t.backupPreflightSessions,
                  count(preflight.sessions),
                ),
                _row(
                  context,
                  t.backupPreflightRoutines,
                  count(preflight.routines),
                ),
                _row(context, t.backupPreflightNotes, count(preflight.notes)),
                _row(context, t.backupPreflightMedia, count(preflight.media)),
                _row(context, t.backupPreflightFiles, '${preflight.files}'),
                _row(
                  context,
                  t.backupPreflightExpanded,
                  '${(preflight.uncompressedBytes / (1024 * 1024)).toStringAsFixed(1)} MiB',
                  last: true,
                ),
              ],
            ),
          ),
          if (preflight.issues.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final issue in preflight.issues)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      preflight.safe
                          ? PhosphorIconsRegular.warningCircle
                          : PhosphorIconsRegular.xCircle,
                      color: preflight.safe ? gc.warn : gc.danger,
                      size: 17,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        issue,
                        style: AppTheme.f(
                          12.5,
                          color: gc.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 18),
          if (preflight.safe) ...[
            PrimaryButton(
              label: t.backupPreflightReplace,
              onTap: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 8),
          ],
          GhostButton(
            label: t.cancel,
            icon: PhosphorIconsRegular.x,
            onTap: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    bool last = false,
  }) {
    final gc = context.gc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(
                bottom: BorderSide(color: gc.border.withValues(alpha: .35)),
              ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: AppTheme.f(13, color: gc.textSecondary)),
          ),
          Text(
            value,
            style: AppTheme.f(13, weight: FontWeight.w700, color: gc.text),
          ),
        ],
      ),
    );
  }
}
