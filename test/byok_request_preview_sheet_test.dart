import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/byok_ai_types.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/byok_request_preview_sheet.dart';

void main() {
  final config = ByokAiConfig(
    providerId: AiProviderId.gemini,
    model: 'gemini-test-model',
    endpoint: Uri.parse('https://generativelanguage.googleapis.com/v1beta'),
    schemaVersion: ByokAiConfig.currentSchemaVersion,
  );
  final preview = ByokPreview(
    requestId: 'preview-1',
    config: config,
    endpoint: Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-test-model:generateContent',
    ),
    request: ByokRequest(
      requestId: 'preview-1',
      workflowId: AiWorkflowId.routinePlan,
      systemText: 'Return JSON only.',
      userText: 'Create a three-day routine.',
      dataCategories: const ['training settings'],
      attachments: [ByokAttachment(name: 'label.jpg', mimeType: 'image/jpeg', bytes: base64Decode('AQID'))],
    ),
    requestHash: 'hash',
    estimatedBytes: 128,
    estimatedTokens: 10,
  );

  Widget app(Future<void> Function(BuildContext) openSheet) => MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: Builder(
        builder: (context) =>
            FilledButton(onPressed: () => openSheet(context), child: const Text('Open preview')),
      ),
    ),
  );

  testWidgets('shows exact provider, endpoint, prompt parts, and size before Send', (tester) async {
    bool? decision;
    await tester.pumpWidget(
      app((context) async {
        decision = await showByokRequestPreviewSheet(context, preview: preview);
      }),
    );
    await tester.tap(find.text('Open preview'));
    await tester.pumpAndSettle();

    expect(find.text('Gemini'), findsOneWidget);
    expect(find.text(preview.endpoint.toString()), findsOneWidget);
    expect(find.text('Return JSON only.'), findsOneWidget);
    expect(find.text('Create a three-day routine.'), findsOneWidget);
    expect(find.text('label.jpg'), findsOneWidget);
    expect(find.text('image/jpeg · 3 B'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text(t.byokPreviewSerializedBytes(preview.estimatedBytes)), findsOneWidget);
    expect(find.byKey(const ValueKey('byok-preview-send')), findsOneWidget);
    expect(decision, isNull);

    await tester.tap(find.byKey(const ValueKey('byok-preview-send')));
    await tester.pumpAndSettle();
    expect(decision, isTrue);
  });

  testWidgets('cancel returns false without confirming dispatch', (tester) async {
    bool? decision;
    await tester.pumpWidget(
      app((context) async {
        decision = await showByokRequestPreviewSheet(context, preview: preview);
      }),
    );
    await tester.tap(find.text('Open preview'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('byok-preview-cancel')));
    await tester.pumpAndSettle();

    expect(decision, isFalse);
  });

  testWidgets('OpenAI preview localizes shared provider copy to the selected provider', (tester) async {
    setAppLanguage('de');
    final openAiConfig = ByokAiConfig(
      providerId: AiProviderId.openAi,
      model: 'gpt-4.1-mini',
      endpoint: AiProviderId.openAi.defaultEndpoint,
      schemaVersion: ByokAiConfig.currentSchemaVersion,
    );
    final openAiPreview = ByokPreview(
      requestId: 'openai-preview-1',
      config: openAiConfig,
      endpoint: Uri.parse('https://api.openai.com/v1/chat/completions'),
      request: preview.request,
      requestHash: 'openai-hash',
      estimatedBytes: 128,
      estimatedTokens: 10,
    );

    await tester.pumpWidget(
      app((context) async {
        await showByokRequestPreviewSheet(context, preview: openAiPreview);
      }),
    );
    await tester.tap(find.text('Open preview'));
    await tester.pumpAndSettle();

    expect(find.text('OpenAI'), findsOneWidget);
    expect(find.text('An OpenAI senden'), findsOneWidget);
    expect(find.text(byokProviderText(t.byokPreviewDisclosure, 'OpenAI')), findsOneWidget);
    expect(find.text(byokProviderText(t.byokPreviewSizeNote, 'OpenAI')), findsOneWidget);
    setAppLanguage('en');
  });

  testWidgets('Anthropic preview localizes shared provider copy to the selected provider', (tester) async {
    setAppLanguage('de');
    final anthropicConfig = ByokAiConfig(
      providerId: AiProviderId.anthropic,
      model: 'claude-test-model',
      endpoint: AiProviderId.anthropic.defaultEndpoint,
      schemaVersion: ByokAiConfig.currentSchemaVersion,
    );
    final anthropicPreview = ByokPreview(
      requestId: 'anthropic-preview-1',
      config: anthropicConfig,
      endpoint: Uri.parse('https://api.anthropic.com/v1/messages'),
      request: preview.request,
      requestHash: 'anthropic-hash',
      estimatedBytes: 128,
      estimatedTokens: 10,
    );

    await tester.pumpWidget(
      app((context) async {
        await showByokRequestPreviewSheet(context, preview: anthropicPreview);
      }),
    );
    await tester.tap(find.text('Open preview'));
    await tester.pumpAndSettle();

    expect(find.text('Anthropic'), findsOneWidget);
    expect(find.text('An Anthropic senden'), findsOneWidget);
    expect(find.text(byokProviderText(t.byokPreviewDisclosure, 'Anthropic')), findsOneWidget);
    expect(find.text(byokProviderText(t.byokPreviewSizeNote, 'Anthropic')), findsOneWidget);
    setAppLanguage('en');
  });
}
