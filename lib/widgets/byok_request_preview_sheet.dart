import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/byok_ai_types.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'ui_kit.dart';

Future<bool> showByokRequestPreviewSheet(
  BuildContext context, {
  required ByokPreview preview,
  String? sendLabel,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ByokRequestPreviewSheet(preview: preview, sendLabel: sendLabel),
    ) ??
    false;

final class ByokRequestPreviewSheet extends StatelessWidget {
  const ByokRequestPreviewSheet({super.key, required this.preview, this.sendLabel});

  final ByokPreview preview;
  final String? sendLabel;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final promptBytes =
        utf8.encode(preview.request.systemText).length + utf8.encode(preview.request.userText).length;
    return FractionallySizedBox(
      heightFactor: 0.9,
      child: Container(
        padding: sheetPad(context),
        decoration: sheetDecoration(gc),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            const SizedBox(height: 12),
            Text(
              t.byokPreviewTitle,
              style: AppTheme.f(21, weight: FontWeight.w800, color: gc.text),
            ),
            const SizedBox(height: 6),
            Text(
              byokProviderText(t.byokPreviewDisclosure, preview.config.providerId.displayName),
              style: AppTheme.f(13, color: gc.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _metadataCard(context, promptBytes),
                    if (preview.request.dataCategories.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _section(
                        context,
                        t.byokPreviewDataSummary,
                        SelectableText(
                          preview.request.dataCategories.join(' · '),
                          style: AppTheme.f(13, color: gc.text, height: 1.4),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _section(
                      context,
                      t.byokPreviewSystemInstruction,
                      SelectableText(
                        preview.request.systemText,
                        key: const ValueKey('byok-preview-system-text'),
                        style: AppTheme.f(12.5, color: gc.text, height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _section(
                      context,
                      t.byokPreviewUserContent,
                      SelectableText(
                        preview.request.userText,
                        key: const ValueKey('byok-preview-user-text'),
                        style: AppTheme.f(12.5, color: gc.text, height: 1.4),
                      ),
                    ),
                    for (var index = 0; index < preview.request.attachments.length; index++) ...[
                      const SizedBox(height: 12),
                      _attachmentSection(context, preview.request.attachments[index], index),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const ValueKey('byok-preview-send'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                sendLabel ?? byokProviderText(t.byokPreviewSend, preview.config.providerId.displayName),
              ),
            ),
            TextButton(
              key: const ValueKey('byok-preview-cancel'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(t.cancel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metadataCard(BuildContext context, int promptBytes) {
    final gc = context.gc;
    return _section(
      context,
      t.byokPreviewRequestDetails,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _detailRow(context, t.byokPreviewProvider, value: preview.config.providerId.displayName),
          _detailRow(context, t.byokPreviewModel, value: ltr(preview.config.model)),
          _detailRow(context, t.byokPreviewEndpoint, value: ltr(preview.endpoint.toString())),
          _detailRow(context, t.byokPreviewPromptBytes(promptBytes)),
          _detailRow(context, t.byokPreviewSerializedBytes(preview.estimatedBytes)),
          _detailRow(context, t.byokPreviewOutputTokens(preview.request.maxOutputTokens), last: true),
          const SizedBox(height: 8),
          Text(
            byokProviderText(t.byokPreviewSizeNote, preview.config.providerId.displayName),
            style: AppTheme.f(11.5, color: gc.textTertiary, height: 1.35),
          ),
        ],
      ),
    );
  }

  Widget _attachmentSection(BuildContext context, ByokAttachment attachment, int index) {
    final gc = context.gc;
    return _section(
      context,
      t.byokPreviewAttachmentTitle(index + 1),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectableText(ltr(attachment.name), style: AppTheme.f(12.5, color: gc.text)),
          const SizedBox(height: 4),
          Text(
            ltr('${attachment.mimeType} · ${attachment.bytes.length} B'),
            style: AppTheme.f(11.5, color: gc.textSecondary),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              Uint8List.fromList(attachment.bytes),
              semanticLabel: attachment.name,
              cacheWidth: 512,
              cacheHeight: 512,
              height: 180,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Container(
                height: 100,
                alignment: Alignment.center,
                color: gc.bgRaised,
                child: Text(t.byokPreviewImageUnavailable, style: AppTheme.f(12, color: gc.textSecondary)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, Widget child) {
    final gc = context.gc;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: gc.bgRaised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: gc.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTheme.f(12.5, weight: FontWeight.w700, color: gc.textSecondary),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _detailRow(BuildContext context, String label, {String? value, bool last = false}) {
    final gc = context.gc;
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 7),
      child: value == null
          ? SelectableText(label, style: AppTheme.f(11.5, color: gc.text))
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 108,
                  child: Text(label, style: AppTheme.f(11.5, color: gc.textSecondary)),
                ),
                Expanded(
                  child: SelectableText(value, style: AppTheme.f(11.5, color: gc.text)),
                ),
              ],
            ),
    );
  }
}
