import 'dart:async';

import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../services/ble_scale.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import '../widgets/ui_kit.dart';

Future<double?> showBleScaleSheet(BuildContext context) => showAppSheet<double>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => const _BleScaleSheet(),
);

class _BleScaleSheet extends StatefulWidget {
  const _BleScaleSheet();

  @override
  State<_BleScaleSheet> createState() => _BleScaleSheetState();
}

class _BleScaleSheetState extends State<_BleScaleSheet> {
  final _devices = <String, BleScaleCandidate>{};
  final _service = BleScaleService.instance;
  final _subscriptions = <StreamSubscription<Object?>>[];
  BleScaleMeasurement? _measurement;
  BleScaleCandidate? _connecting;
  BleScaleCandidate? _rejectedPairing;
  bool _starting = true;
  bool _diagnostics = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _subscriptions.add(
      _service.candidates.listen((candidate) {
        if (!mounted) return;
        final previous = _devices[candidate.address];
        if (previous != null && previous.connectable && previous.rssi == candidate.rssi && candidate.rssi < -100) return;
        setState(() => _devices[candidate.address] = candidate);
      }),
    );
    _subscriptions.add(
      _service.measurements.listen((measurement) {
        if (!mounted) return;
        setState(() {
          _measurement = measurement;
          _error = null;
          _connecting = null;
        });
      }),
    );
    _subscriptions.add(
      _service.states.listen((state) {
        if (!mounted) return;
        setState(() {
          if (state['message'] case final message? when '$message'.isNotEmpty) {
            if (state['pairingRejected'] == true && _connecting?.paired == true) {
              _rejectedPairing = _connecting;
            }
            _error = '$message';
            _connecting = null;
          }
          if (state['state'] == 'disconnected') _connecting = null;
        });
      }),
    );
    unawaited(_start());
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_service.stopScan());
    unawaited(_service.disconnect());
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _starting = true;
      _error = null;
      _measurement = null;
      _connecting = null;
      _rejectedPairing = null;
    });
    await _service.stopScan();
    var status = await _service.status();
    if (status.supported && status.enabled && !status.scanGranted) {
      await _service.requestPermissions();
      status = await _service.status();
    }
    _devices.removeWhere((_, candidate) => candidate.paired);
    for (final address in status.pairedAddresses) {
      _devices[address] = BleScaleCandidate(
        address: address,
        name: 'TY',
        rssi: -127,
        standard: false,
        driver: 'silvergear-tuya',
        connectable: false,
        paired: true,
        services: const [],
      );
    }
    if (!status.supported) {
      _error = t.bleScaleUnavailable;
    } else if (!status.enabled) {
      _error = t.bleScaleBluetoothOff;
    } else if (!status.scanGranted) {
      _error = t.bleScalePermissionRequired;
    } else if (!await _service.startScan(diagnostics: _diagnostics)) {
      _error = t.bleScaleScanFailed;
    }
    if (!mounted) return;
    setState(() {
      _starting = false;
    });
  }

  Future<void> _connect(BleScaleCandidate candidate, {bool pairAgain = false}) async {
    if (candidate.driver == 'unsupported' || !candidate.connectable) return;
    setState(() {
      _connecting = candidate;
      _rejectedPairing = null;
      _measurement = null;
      _error = null;
    });
    var outcome = pairAgain ? 'credentials-required' : await _service.connect(candidate.address);
    if (outcome == 'credentials-required' && mounted) {
      final pairedAddress = await _showTuyaCredentials(context, candidate);
      if (pairedAddress != null && mounted) outcome = await _service.connect(pairedAddress);
      if (pairedAddress == null) {
        if (mounted) setState(() => _connecting = null);
        return;
      }
    }
    if (outcome != 'connecting' && mounted) {
      setState(() {
        _connecting = null;
        _error = outcome == 'unsupported' ? t.bleScaleDriverNeeded : t.bleScaleConnectFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final devices = _devices.values.toList()..sort(compareBleScaleCandidates);
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      decoration: sheetDecoration(gc),
      child: SingleChildScrollView(
        padding: sheetPad(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            const SizedBox(height: 16),
            SheetTitle(t.bleScaleTitle, subtitle: t.bleScaleSubtitle),
            const SizedBox(height: 16),
            if (_measurement case final measurement?) ...[
              _measurementCard(gc, measurement),
              const SizedBox(height: 16),
              PrimaryButton(
                label: t.bleScaleUseReading,
                onTap: () => Navigator.of(context).pop(measurement.weightKg),
              ),
              const SizedBox(height: 8),
              GhostButton(
                label: t.bleScaleScanAgain,
                icon: PhosphorIconsRegular.arrowClockwise,
                onTap: _start,
              ),
            ] else ...[
              if (_starting)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Center(child: CircularProgressIndicator(color: gc.teal)),
                )
              else if (_error != null) ...[
                _message(gc, _error!, PhosphorIconsRegular.warningCircle, warning: true),
                if (_rejectedPairing case final candidate?)
                  TextButton(
                    onPressed: () => _connect(candidate, pairAgain: true),
                    child: Text(t.bleScaleTuyaPairTitle),
                  ),
              ]
              else if (devices.isEmpty)
                _message(gc, t.bleScaleSearching, PhosphorIconsRegular.broadcast, waiting: true)
              else
                for (final candidate in devices) ...[
                  _candidateCard(gc, candidate),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 12),
              GhostButton(
                label: _diagnostics ? t.bleScaleDiagnosticsOn : t.bleScaleDiagnostics,
                icon: PhosphorIconsRegular.bug,
                onTap: () {
                  setState(() => _diagnostics = !_diagnostics);
                  unawaited(_start());
                },
              ),
              if (_diagnostics)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    t.bleScaleDiagnosticsHint,
                    textAlign: TextAlign.center,
                    style: AppTheme.f(10.5, color: gc.textTertiary, height: 1.35),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _measurementCard(GymColors gc, BleScaleMeasurement measurement) => SoftCard(
    radius: 22,
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
    child: Column(
      children: [
        Icon(PhosphorIconsFill.scales, size: 30, color: gc.teal),
        const SizedBox(height: 12),
        Text(
          '${fit.weightValue(measurement.weightKg)} ${fit.units}',
          style: AppTheme.f(46, weight: FontWeight.w800, color: gc.text, height: 1),
        ),
        const SizedBox(height: 6),
        Text(
          t.bleScaleReadingReady,
          textAlign: TextAlign.center,
          style: AppTheme.f(12.5, weight: FontWeight.w600, color: gc.textSecondary),
        ),
      ],
    ),
  );

  Widget _candidateCard(GymColors gc, BleScaleCandidate candidate) {
    final active = _connecting?.address == candidate.address;
    return Pressable(
      scale: candidate.paired || (candidate.driver != 'unsupported' && candidate.connectable) ? 0.98 : 1,
      onTap: candidate.paired && !candidate.connectable
          ? _start
          : candidate.driver != 'unsupported' && candidate.connectable
          ? () => _connect(candidate)
          : null,
      child: SoftCard(
        radius: 18,
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  candidate.standard ? PhosphorIconsRegular.scales : PhosphorIconsRegular.bluetooth,
                  size: 21,
                  color: candidate.standard ? gc.teal : gc.textSecondary,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        candidate.name,
                        style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        candidate.paired && !candidate.connectable
                            ? t.bleScaleWakePaired
                            : candidate.driver == 'standard'
                            ? t.bleScaleStandard
                            : candidate.driver == 'silvergear-tuya'
                            ? t.bleScaleTuyaDriver
                            : t.bleScaleDriverNeeded,
                        style: AppTheme.f(
                          11.5,
                          color: candidate.driver != 'unsupported' ? gc.teal : gc.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (active)
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: gc.teal),
                  )
                else if (candidate.driver != 'unsupported' && candidate.connectable)
                  Icon(PhosphorIconsBold.caretRight, size: 13, color: gc.textTertiary),
              ],
            ),
            if (candidate.driver == 'silvergear-tuya' && candidate.connectable && !candidate.paired)
              TextButton(
                onPressed: active ? null : () => _connect(candidate, pairAgain: true),
                child: Text(t.bleScaleTuyaPairTitle),
              ),
            if (_diagnostics) ...[
              const SizedBox(height: 8),
              Text(
                [
                  'RSSI ${candidate.rssi}',
                  if (candidate.services.isNotEmpty) 'services ${candidate.services.join(', ')}',
                  if (candidate.manufacturerData.isNotEmpty)
                    'manufacturer ${candidate.manufacturerData.join('; ')}',
                  if (candidate.serviceData.isNotEmpty) 'service data ${candidate.serviceData.join('; ')}',
                ].join('\n'),
                style: AppTheme.f(10.5, color: gc.textTertiary, height: 1.35),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<String?> _showTuyaCredentials(BuildContext context, BleScaleCandidate candidate) async {
    final status = await _service.tuyaProvisioningStatus();
    if (!mounted || !context.mounted) return null;
    return showAppSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => status.configured && status.initialized
          ? _TuyaPairingSheet(candidate: candidate, signedIn: status.signedIn)
          : _TuyaCredentialsSheet(candidate: candidate),
    );
  }

  Widget _message(
    GymColors gc,
    String text,
    IconData icon, {
    bool warning = false,
    bool waiting = false,
  }) => SoftCard(
    radius: 18,
    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 18),
    child: Column(
      children: [
        Icon(icon, size: 28, color: warning ? gc.warn : gc.teal),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: AppTheme.f(13, weight: FontWeight.w600, color: gc.textSecondary, height: 1.4),
        ),
        if (warning) ...[const SizedBox(height: 12), TextButton(onPressed: _start, child: Text(t.nfcRetry))],
        if (waiting) ...[
          const SizedBox(height: 14),
          SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: gc.teal)),
        ],
      ],
    ),
  );
}

class _TuyaPairingSheet extends StatefulWidget {
  const _TuyaPairingSheet({required this.candidate, required this.signedIn});

  final BleScaleCandidate candidate;
  final bool signedIn;

  @override
  State<_TuyaPairingSheet> createState() => _TuyaPairingSheetState();
}

class _TuyaPairingSheetState extends State<_TuyaPairingSheet> {
  final _service = BleScaleService.instance;
  final _subscriptions = <StreamSubscription<Map<String, dynamic>>>[];
  bool _loading = false;
  bool _pairing = false;
  bool _manual = false;
  bool _consented = false;
  String? _error;
  List<TuyaHome> _homes = const [];
  int? _homeId;

  @override
  void initState() {
    super.initState();
    _subscriptions.add(
      _service.states.listen((state) {
        if (!mounted) return;
        if (state['state'] == 'tuya-paired') {
          Navigator.of(context).pop('${state['address'] ?? widget.candidate.address}');
        } else if (state['message'] case final message? when '$message'.isNotEmpty) {
          setState(() {
            _error = '$message';
            _pairing = false;
          });
        }
      }),
    );
    if (widget.signedIn) unawaited(_loadHomes());
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_service.stopTuyaPairing());
    super.dispose();
  }

  Future<void> _createPairingAccount() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final created = await _service.createTuyaPairingAccount();
    if (!mounted) return;
    if (!created) {
      setState(() {
        _loading = false;
        _error = t.bleScaleTuyaPairFailed;
      });
      return;
    }
    await _loadHomes();
  }

  Future<void> _loadHomes() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final homes = await _service.tuyaHomes();
    if (!mounted) return;
    setState(() {
      _homes = homes;
      _homeId = homes.length == 1 ? homes.first.id : _homeId;
      _loading = false;
      if (homes.isEmpty) _error = t.bleScaleTuyaPairFailed;
    });
  }

  Future<void> _startPairing() async {
    final homeId = _homeId;
    if (homeId == null) return;
    setState(() {
      _pairing = true;
      _error = null;
    });
    final started = await _service.startTuyaPairing(address: widget.candidate.address, homeId: homeId);
    if (!mounted) return;
    if (!started) {
      setState(() {
        _pairing = false;
        _error = t.bleScaleTuyaPairFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    if (_manual) return _TuyaCredentialsSheet(candidate: widget.candidate);
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      decoration: sheetDecoration(gc),
      child: SingleChildScrollView(
        padding: sheetPad(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            const SizedBox(height: 16),
            SheetTitle(t.bleScaleTuyaPairTitle, subtitle: widget.candidate.name),
            const SizedBox(height: 10),
            Text(t.bleScaleTuyaPairHint, style: AppTheme.f(12.5, color: gc.textSecondary, height: 1.4)),
            const SizedBox(height: 16),
            if (_homes.isEmpty) ...[
              CheckboxListTile(
                value: _consented,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) => setState(() => _consented = value == true),
                title: Text(
                  t.bleScaleTuyaConsent,
                  style: AppTheme.f(11.5, color: gc.textSecondary, height: 1.35),
                ),
              ),
            ] else ...[
              DropdownButtonFormField<int>(
                initialValue: _homeId,
                decoration: InputDecoration(
                  labelText: t.bleScaleTuyaHome,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                items: [for (final home in _homes) DropdownMenuItem(value: home.id, child: Text(home.name))],
                onChanged: (value) => setState(() => _homeId = value),
              ),
              const SizedBox(height: 14),
              Text(t.bleScaleTuyaResetHint, style: AppTheme.f(11.5, color: gc.warn, height: 1.4)),
            ],
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Text(
                error,
                style: AppTheme.f(12, weight: FontWeight.w600, color: gc.warn),
              ),
            ],
            const SizedBox(height: 16),
            if (_pairing)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    CircularProgressIndicator(color: gc.teal),
                    const SizedBox(height: 12),
                    Text(
                      t.bleScaleTuyaPairing,
                      textAlign: TextAlign.center,
                      style: AppTheme.f(12, color: gc.textSecondary),
                    ),
                  ],
                ),
              )
            else
              PrimaryButton(
                label: _homes.isNotEmpty ? t.bleScaleTuyaStartPair : t.bleScaleTuyaPairAccount,
                onTap: _loading
                    ? null
                    : _homes.isNotEmpty
                    ? (_homeId == null ? null : _startPairing)
                    : (_consented ? _createPairingAccount : null),
              ),
            const SizedBox(height: 8),
            GhostButton(
              label: t.bleScaleTuyaManual,
              icon: PhosphorIconsRegular.key,
              onTap: () => setState(() => _manual = true),
            ),
          ],
        ),
      ),
    );
  }
}

class _TuyaCredentialsSheet extends StatefulWidget {
  const _TuyaCredentialsSheet({required this.candidate});

  final BleScaleCandidate candidate;

  @override
  State<_TuyaCredentialsSheet> createState() => _TuyaCredentialsSheetState();
}

class _TuyaCredentialsSheetState extends State<_TuyaCredentialsSheet> {
  final _deviceId = TextEditingController();
  final _uuid = TextEditingController();
  final _localKey = TextEditingController();
  final _secKey = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _deviceId.dispose();
    _uuid.dispose();
    _localKey.dispose();
    _secKey.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await BleScaleService.instance.saveTuyaCredentials(
      widget.candidate.address,
      deviceId: _deviceId.text,
      uuid: _uuid.text,
      localKey: _localKey.text,
      secKey: _secKey.text,
    );
    if (!mounted) return;
    if (!saved) {
      setState(() => _error = t.bleScaleTuyaInvalid);
      return;
    }
    Navigator.of(context).pop(widget.candidate.address);
  }

  Widget _field(
    BuildContext context,
    TextEditingController controller,
    String label, {
    bool secret = false,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
    decoration: BoxDecoration(color: context.gc.bgRaised2, borderRadius: BorderRadius.circular(14)),
    child: TextField(
      controller: controller,
      obscureText: secret,
      autocorrect: false,
      enableSuggestions: false,
      cursorColor: context.gc.teal,
      style: AppTheme.f(13.5, weight: FontWeight.w600, color: context.gc.text),
      decoration: InputDecoration(
        border: InputBorder.none,
        labelText: label,
        labelStyle: AppTheme.f(12, color: context.gc.textTertiary),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      decoration: sheetDecoration(gc),
      child: SingleChildScrollView(
        padding: sheetPad(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            const SizedBox(height: 16),
            SheetTitle(t.bleScaleTuyaTitle, subtitle: widget.candidate.name),
            const SizedBox(height: 10),
            Text(t.bleScaleTuyaHint, style: AppTheme.f(12.5, color: gc.textSecondary, height: 1.4)),
            const SizedBox(height: 16),
            _field(context, _deviceId, t.bleScaleTuyaDeviceId),
            _field(context, _uuid, t.bleScaleTuyaUuid),
            _field(context, _localKey, t.bleScaleTuyaLocalKey, secret: true),
            _field(context, _secKey, t.bleScaleTuyaSecKey, secret: true),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  error,
                  style: AppTheme.f(12, weight: FontWeight.w600, color: gc.warn),
                ),
              ),
            Text(t.bleScaleTuyaSecurity, style: AppTheme.f(10.5, color: gc.textTertiary, height: 1.35)),
            const SizedBox(height: 16),
            PrimaryButton(label: t.bleScaleTuyaSave, onTap: _save),
          ],
        ),
      ),
    );
  }
}
