import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../services/byok_ai_service.dart';
import '../services/byok_ai_types.dart';
import '../services/byok_credential_store.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'byok_request_preview_sheet.dart';
import 'dialogs.dart';

final class ByokAiSettingsCard extends StatefulWidget {
  const ByokAiSettingsCard({super.key, required this.state, required this.service});

  final FitState state;
  final ByokAiService service;

  @override
  State<ByokAiSettingsCard> createState() => _ByokAiSettingsCardState();
}

final class _ByokAiSettingsCardState extends State<ByokAiSettingsCard> {
  late final TextEditingController _modelController;
  final _keyController = TextEditingController();
  late AiProviderId _providerId;
  bool _consent = false;
  bool _busy = false;
  bool _removeFailed = false;
  String? _message;
  bool _messageIsError = false;

  @override
  void initState() {
    super.initState();
    final config = widget.state.byokAiState.config;
    _providerId = config?.providerId ?? AiProviderId.gemini;
    _modelController = TextEditingController(text: config?.model ?? '');
    _consent = widget.state.byokAiState.enabled;
  }

  @override
  void dispose() {
    _modelController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;
    setState(() {
      _message = message;
      _messageIsError = error;
    });
  }

  Future<void> _saveConfiguration() async {
    if (_busy) return;
    final config = ByokAiConfig(
      providerId: _providerId,
      model: _modelController.text.trim(),
      endpoint: _providerId.defaultEndpoint,
      schemaVersion: ByokAiConfig.currentSchemaVersion,
    );
    if (!config.isValid) {
      _showMessage(t.byokSettingsInvalidModel(_providerId.displayName), error: true);
      return;
    }

    setState(() => _busy = true);
    var clearKeyAfterSave = false;
    try {
      final key = _keyController.text;
      if (key.isNotEmpty) {
        final saved = await widget.service.saveCredential(key, providerId: _providerId);
        if (saved is! CredentialStoreSuccess<void>) {
          _showMessage(t.byokSettingsStorageUnavailable, error: true);
          return;
        }
        clearKeyAfterSave = true;
      }
      widget.state.setByokAiConfiguration(config);
      _consent = false;
      _removeFailed = false;
      _showMessage(key.isEmpty ? t.byokSettingsConfigSaved : t.byokSettingsKeySaved);
    } finally {
      if (mounted) {
        if (clearKeyAfterSave) _keyController.clear();
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _setEnabled(bool enabled) async {
    if (_busy) return;
    if (!enabled) {
      widget.state.setByokAiEnabled(false);
      _showMessage(t.byokSettingsByokOff);
      return;
    }
    if (!_consent) {
      _showMessage(t.byokSettingsConsentNeeded, error: true);
      return;
    }
    final config = widget.state.byokAiState.config;
    if (config == null || config.providerId != _providerId || config.model != _modelController.text.trim()) {
      _showMessage(t.byokSettingsSaveBeforeEnable, error: true);
      return;
    }

    setState(() => _busy = true);
    try {
      final result = await widget.service.hasCredential(providerId: config.providerId);
      if (result case CredentialStoreSuccess<bool>(:final value)) {
        if (!value) {
          _showMessage(t.byokSettingsKeyNeeded(config.providerId.displayName), error: true);
          return;
        }
        widget.state.setByokAiEnabled(true);
        _showMessage(t.byokSettingsEnabled(config.providerId.displayName));
      } else {
        _showMessage(t.byokSettingsStorageUnavailable, error: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _testConnection() async {
    if (_busy) return;
    final config = widget.state.byokAiState.config;
    if (config == null || config.providerId != _providerId || config.model != _modelController.text.trim()) {
      _showMessage(t.byokSettingsSaveBeforeEnable, error: true);
      return;
    }

    final preview = widget.service.createConnectionTestPreview(
      config: config,
      dataCategory: t.byokTestDataCategory,
    );
    final confirmed = await showByokRequestPreviewSheet(context, preview: preview, sendLabel: t.byokTestSend);
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      final result = await widget.service.sendConnectionTestPreview(
        preview,
        activeConfig: widget.state.byokAiState.config,
      );
      if (result is ByokSuccess && _hasExpectedConnectionTestResponse(result.text)) {
        _showMessage(t.byokTestSuccess);
      } else {
        _showMessage(t.byokTestFailed, error: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openKeyHelp() async {
    final uri = switch (_providerId) {
      AiProviderId.gemini => Uri.parse('https://ai.google.dev/gemini-api/docs/api-key'),
      AiProviderId.openAi => Uri.parse('https://developers.openai.com/api/docs/guides/api-keys'),
      AiProviderId.anthropic => Uri.parse('https://platform.claude.com/docs/en/get-api-key'),
    };
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (mounted) _showMessage(t.byokSettingsKeyHelpUnavailable, error: true);
  }

  bool _hasExpectedConnectionTestResponse(String text) {
    try {
      final decoded = jsonDecode(text);
      return decoded is Map && decoded.length == 1 && decoded['jesselicious_byok_test'] == 'ok';
    } on FormatException {
      return false;
    }
  }

  Future<void> _removeCredential({bool confirm = true}) async {
    if (_busy) return;
    if (confirm) {
      final confirmed = await askConfirm(
        context,
        title: t.byokSettingsRemoveTitle,
        body: t.byokSettingsRemoveBody,
        confirmLabel: t.byokSettingsRemoveKey,
        danger: true,
      );
      if (!confirmed || !mounted) return;
    }

    widget.state.setByokAiEnabled(false);
    setState(() => _busy = true);
    try {
      final result = await widget.service.removeCredential();
      if (result is CredentialStoreSuccess<void>) {
        widget.state.clearByokAiConfiguration();
        _modelController.clear();
        _removeFailed = false;
        _showMessage(t.byokSettingsKeyRemoved);
      } else {
        _removeFailed = true;
        _showMessage(t.byokSettingsRemovalFailed, error: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _selectProvider(AiProviderId? providerId) {
    if (providerId == null || providerId == _providerId || _busy) return;
    setState(() {
      _providerId = providerId;
      _modelController.clear();
      _keyController.clear();
      _consent = false;
      _message = null;
      _removeFailed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final configured = widget.state.byokAiState.config != null;
    return Card(
      color: gc.bgRaised,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _providerId.displayName,
              style: AppTheme.f(17, weight: FontWeight.w700, color: gc.text),
            ),
            const SizedBox(height: 8),
            Text(
              byokProviderText(t.byokPreviewDisclosure, _providerId.displayName),
              style: AppTheme.f(13, weight: FontWeight.w500, color: gc.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<AiProviderId>(
              key: const ValueKey('byok-provider'),
              initialValue: _providerId,
              decoration: InputDecoration(labelText: t.byokPreviewProvider),
              items: [
                for (final provider in AiProviderId.values)
                  DropdownMenuItem(value: provider, child: Text(provider.displayName)),
              ],
              onChanged: _busy ? null : _selectProvider,
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('byok-model'),
              controller: _modelController,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.none,
              decoration: InputDecoration(
                labelText: '${t.byokPreviewModel} ID',
                hintText: t.byokSettingsModelHint,
              ),
            ),
            const SizedBox(height: 8),
            SelectableText(
              '${t.byokPreviewEndpoint}: ${_providerId.defaultEndpoint.host}${_providerId.defaultEndpoint.path}',
              style: AppTheme.f(12, weight: FontWeight.w500, color: gc.textTertiary),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('byok-api-key'),
              controller: _keyController,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: TextInputType.visiblePassword,
              textCapitalization: TextCapitalization.none,
              decoration: InputDecoration(
                labelText: t.byokSettingsProviderApiKey(_providerId.displayName),
                hintText: t.byokSettingsKeyHint,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t.byokSettingsKeyNotice,
              style: AppTheme.f(12, weight: FontWeight.w500, color: gc.textTertiary, height: 1.4),
            ),
            const SizedBox(height: 8),
            Text(
              t.byokSettingsKeyHelp(_providerId.displayName),
              style: AppTheme.f(12, weight: FontWeight.w500, color: gc.textSecondary, height: 1.4),
            ),
            TextButton.icon(
              key: const ValueKey('byok-get-provider-key'),
              onPressed: _busy ? null : _openKeyHelp,
              icon: const Icon(Icons.open_in_new),
              label: Text(t.byokSettingsGetKey(_providerId.displayName)),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const ValueKey('byok-consent'),
              value: _consent,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                t.byokSettingsConsent,
                style: AppTheme.f(13, weight: FontWeight.w500, color: gc.text),
              ),
              onChanged: _busy ? null : (value) => setState(() => _consent = value == true),
            ),
            SwitchListTile(
              key: const ValueKey('byok-enabled'),
              value: widget.state.byokAiState.enabled,
              contentPadding: EdgeInsets.zero,
              title: Text(
                t.byokSettingsUseProvider(_providerId.displayName),
                style: AppTheme.f(14, weight: FontWeight.w600, color: gc.text),
              ),
              onChanged: _busy ? null : _setEnabled,
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const ValueKey('byok-save'),
              onPressed: _busy ? null : _saveConfiguration,
              child: Text(t.byokSettingsSave),
            ),
            if (configured) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                key: const ValueKey('byok-test-connection'),
                onPressed: _busy ? null : _testConnection,
                child: Text(t.byokSettingsTestConnection),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                key: const ValueKey('byok-remove'),
                onPressed: _busy ? null : () => _removeCredential(),
                child: Text(t.byokSettingsRemoveKey),
              ),
            ],
            if (_removeFailed) ...[
              const SizedBox(height: 8),
              TextButton(
                key: const ValueKey('byok-retry-remove'),
                onPressed: _busy ? null : () => _removeCredential(confirm: false),
                child: Text(t.byokSettingsRetryRemoval),
              ),
            ],
            if (_message case final message?) ...[
              const SizedBox(height: 8),
              Text(
                message,
                key: const ValueKey('byok-status'),
                style: AppTheme.f(12, weight: FontWeight.w600, color: _messageIsError ? gc.danger : gc.teal),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
