part of '../nutrition_screen.dart';

Future<ScannerProduct?> showFoodScanner(BuildContext context) =>
    Navigator.of(context).push<ScannerProduct>(MaterialPageRoute(builder: (_) => const FoodScannerScreen()));

class FoodScannerScreen extends StatefulWidget {
  const FoodScannerScreen({super.key});

  @override
  State<FoodScannerScreen> createState() => _FoodScannerScreenState();
}

class _FoodScannerScreenState extends State<FoodScannerScreen> {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.ean8, BarcodeFormat.ean13, BarcodeFormat.upcA, BarcodeFormat.upcE],
  );
  bool _processing = false;
  bool _cameraFailed = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _detect(BarcodeCapture capture) async {
    if (_processing) return;
    String? code;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      code = normalizeBarcode(raw, upcE: barcode.format == BarcodeFormat.upcE);
      if (code != null) break;
    }
    if (code == null) return;
    setState(() {
      _processing = true;
      _error = null;
    });
    await _lookup(code);
  }

  Future<void> _lookup(String code) async {
    try {
      final cached = FoodScannerService.instance.history().any((product) => product.barcode == code);
      if (!cached && !fit.foodOnlineLookup) {
        final allowed = await askConfirm(
          context,
          title: t.scannerLookupTitle,
          body: t.scannerLookupBody,
          confirmLabel: t.scannerLookupAllow,
        );
        if (!mounted) return;
        if (!allowed) {
          setState(() => _processing = false);
          return;
        }
        await fit.setFoodOnlineLookup(true);
      }
      final product = await FoodScannerService.instance.lookup(
        code,
        allowOnline: fit.foodOnlineLookup,
        allowImages: fit.foodProductImages,
        language: fit.language,
      );
      if (mounted) Navigator.of(context).pop(product);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _processing = false;
        _error = switch (error) {
          ScannerLookupException(failure: ScannerLookupFailure.timeout) => t.scannerLookupTimeout,
          ScannerLookupException(failure: ScannerLookupFailure.network) => t.scannerLookupNetwork,
          ScannerLookupException(failure: ScannerLookupFailure.invalidData) => t.scannerLookupFailed,
          FormatException() || StateError() =>
            '$error'.replaceFirst(RegExp(r'^(FormatException|Bad state): '), ''),
          _ => t.scannerLookupFailed,
        };
      });
    }
  }

  Future<void> _retryCamera() async {
    setState(() {
      _error = null;
      _cameraFailed = false;
    });
    try {
      await _controller.start();
    } on MobileScannerException {
      if (mounted) setState(() => _error = t.scannerCameraUnavailable);
    }
  }

  Widget _cameraError(BuildContext context, MobileScannerException error) {
    if (!_cameraFailed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_cameraFailed) setState(() => _cameraFailed = true);
      });
    }
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: Colors.black,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(PhosphorIconsRegular.cameraSlash, color: Colors.white, size: 42),
                const SizedBox(height: 18),
                Text(
                  denied ? t.scannerCameraPermissionTitle : t.scannerCameraUnavailableTitle,
                  textAlign: TextAlign.center,
                  style: AppTheme.f(18, weight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  denied ? t.scannerCameraPermissionBody : t.scannerCameraUnavailable,
                  textAlign: TextAlign.center,
                  style: AppTheme.f(13, color: Colors.white70, height: 1.4),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: denied
                      ? () => AppSettings.openAppSettings(type: AppSettingsType.settings)
                      : _retryCamera,
                  child: Text(denied ? t.scannerCameraOpenSettings : t.nfcRetry),
                ),
                if (denied) ...[
                  const SizedBox(height: 4),
                  TextButton(onPressed: _retryCamera, child: Text(t.nfcRetry)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _manual() async {
    final product = await showScannerManual(context);
    if (product != null && mounted) Navigator.of(context).pop(product);
  }

  Future<void> _history() async {
    final product = await showScannerHistory(context);
    if (product != null && mounted) Navigator.of(context).pop(product);
  }

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(controller: _controller, onDetect: _detect, errorBuilder: _cameraError),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x99000000), Colors.transparent, Color(0xCC000000)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(PhosphorIconsBold.x, color: Colors.white),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: _history,
                        tooltip: t.scannerHistoryTooltip,
                        icon: const Icon(PhosphorIconsRegular.clockCounterClockwise, color: Colors.white),
                      ),
                      if (!_cameraFailed)
                        IconButton(
                          onPressed: () => _controller.toggleTorch(),
                          tooltip: t.scannerFlashTooltip,
                          icon: const Icon(PhosphorIconsRegular.flashlight, color: Colors.white),
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                if (!_cameraFailed)
                  Container(
                    width: math.min(MediaQuery.sizeOf(context).width - 48, 420),
                    height: 180,
                    decoration: BoxDecoration(
                      border: Border.all(color: gc.teal, width: 2),
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                if (!_cameraFailed) ...[
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Text(
                      t.scannerAimBarcode,
                      textAlign: TextAlign.center,
                      style: AppTheme.f(14, weight: FontWeight.w700, color: Colors.white, height: 1.4),
                    ),
                  ),
                ],
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: AppTheme.f(12.5, weight: FontWeight.w600, color: gc.warn, height: 1.35),
                    ),
                  ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Column(
                    children: [
                      TextButton.icon(
                        onPressed: _manual,
                        icon: const Icon(PhosphorIconsRegular.keyboard, color: Colors.white),
                        label: Text(
                          t.scannerEnterManually,
                          style: AppTheme.f(13.5, weight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                      Text(
                        t.scannerCameraLocal,
                        textAlign: TextAlign.center,
                        style: AppTheme.f(11.5, weight: FontWeight.w500, color: Colors.white70, height: 1.35),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_processing)
            const ColoredBox(
              color: Color(0x66000000),
              child: Center(child: CircularProgressIndicator(color: Colors.white)),
            ),
        ],
      ),
    );
  }
}

Future<bool?> showScannerPreview(BuildContext context, ScannerProduct product) =>
    _sheet<bool>(context, (sheet) {
      final gc = sheet.gc;
      final nutrients = product.per100;
      final rows = <(String, String)>[
        if (nutrients.kcal != null) (t.scannerEnergy, _energy(nutrients.kcal!)),
        if (nutrients.protein != null) (t.scannerProtein, '${_g(nutrients.protein!)} g'),
        if (nutrients.carbs != null) (t.scannerCarbohydrates, '${_g(nutrients.carbs!)} g'),
        if (nutrients.fat != null) (t.scannerFat, '${_g(nutrients.fat!)} g'),
        if (nutrients.fiber != null) (t.scannerFiber, '${_g(nutrients.fiber!)} g'),
        if (nutrients.sugar != null) (t.scannerSugar, '${_g(nutrients.sugar!)} g'),
        if (nutrients.sodium != null) (t.scannerSodium, '${_g(nutrients.sodium!)} g'),
      ];
      return _sheetFrame(sheet, [
        SheetTitle(product.name, subtitle: product.brand.isEmpty ? product.barcode : product.brand),
        if (product.imageCache.isNotEmpty && File(product.imageCache).existsSync()) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.file(File(product.imageCache), height: 120, width: double.infinity, fit: BoxFit.contain),
          ),
          const SizedBox(height: 6),
          Text(t.scannerImageCached,
              textAlign: TextAlign.center,
              style: AppTheme.f(10.5, color: gc.textTertiary)),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 8),
        if (product.serving.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(t.scannerServing(product.serving),
                textAlign: TextAlign.center,
                style: AppTheme.f(12.5, weight: FontWeight.w600, color: gc.textSecondary)),
          ),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(t.scannerNoValues,
                textAlign: TextAlign.center,
                style: AppTheme.f(13, weight: FontWeight.w600, color: gc.textSecondary)),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: gc.bgRaised2, borderRadius: BorderRadius.circular(18)),
            child: Column(children: [
              for (final (index, row) in rows.indexed) ...[
                if (index > 0) Divider(height: 1, color: gc.border),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(children: [
                    Expanded(child: Text(row.$1,
                        style: AppTheme.f(13, weight: FontWeight.w600, color: gc.textSecondary))),
                    Text(row.$2, style: AppTheme.f(13, weight: FontWeight.w800, color: gc.text)),
                  ]),
                ),
              ],
            ]),
          ),
        const SizedBox(height: 10),
        Text(t.scannerSource,
            textAlign: TextAlign.center,
            style: AppTheme.f(11.5, weight: FontWeight.w500, color: gc.textTertiary)),
        const SizedBox(height: 18),
        PrimaryButton(label: t.scannerUseValues, onTap: () => Navigator.of(sheet).pop(true)),
        const SizedBox(height: 8),
        GhostButton(label: t.cancel, icon: PhosphorIconsRegular.x,
            onTap: () => Navigator.of(sheet).pop(false)),
      ]);
    });

Future<ScannerProduct?> showScannerHistory(BuildContext context) =>
    _sheet<ScannerProduct?>(context, (_) => const _ScannerHistory());

class _ScannerHistory extends StatefulWidget {
  const _ScannerHistory();

  @override
  State<_ScannerHistory> createState() => _ScannerHistoryState();
}

class _ScannerHistoryState extends State<_ScannerHistory> {
  Future<void> _clear() async {
    final confirmed = await askConfirm(
      context,
      title: t.scannerClearTitle,
      body: t.scannerClearBody,
      confirmLabel: t.scannerClearConfirm,
    );
    if (!confirmed || !mounted) return;
    await FoodScannerService.instance.clearHistory();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final products = FoodScannerService.instance.history();
    final gc = context.gc;
    return _sheetFrame(context, [
      SheetTitle(t.scannerHistoryTitle, subtitle: t.scannerHistorySubtitle),
      const SizedBox(height: 16),
      if (products.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 42),
          child: Center(
            child: Text(
              t.scannerHistoryEmpty,
              style: AppTheme.f(14, weight: FontWeight.w600, color: gc.textSecondary),
            ),
          ),
        )
      else
        Container(
          decoration: BoxDecoration(color: gc.bgRaised, borderRadius: BorderRadius.circular(22)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, product) in products.indexed) ...[
                if (index > 0) Divider(height: 1, color: gc.border),
                _FoodRow(
                  leading: Icon(PhosphorIconsRegular.barcode, color: gc.textSecondary),
                  title: product.brand.isEmpty ? product.name : '${product.brand} ${product.name}',
                  detail: product.barcode,
                  onTap: () async {
                    final current = await FoodScannerService.instance.lookup(
                      product.barcode,
                      allowOnline: fit.foodOnlineLookup,
                      allowImages: fit.foodProductImages,
                      language: fit.language,
                    );
                    if (mounted && context.mounted) Navigator.of(context).pop(current);
                  },
                ),
              ],
            if (products.isNotEmpty) ...[
              const SizedBox(height: 12),
              GhostButton(
                label: t.scannerClearConfirm,
                icon: PhosphorIconsRegular.trash,
                onTap: _clear,
              ),
            ],
            ],
          ),
        ),
    ]);
  }
}

Future<ScannerProduct?> showScannerManual(BuildContext context) =>
    _sheet<ScannerProduct?>(context, (_) => const _ScannerManual());

class _ScannerManual extends StatefulWidget {
  const _ScannerManual();

  @override
  State<_ScannerManual> createState() => _ScannerManualState();
}

class _ScannerManualState extends State<_ScannerManual> {
  final _barcode = TextEditingController();
  final _name = TextEditingController();
  final _serving = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _barcode.dispose();
    _name.dispose();
    _serving.dispose();
    super.dispose();
  }

  void _save() {
    if (normalizeBarcode(_barcode.text) == null || _name.text.trim().isEmpty) {
      setState(() => _error = t.scannerManualInvalid);
      return;
    }
    Navigator.of(context).pop(
      FoodScannerService.instance.manual(
        barcode: _barcode.text,
        name: _name.text,
        serving: _serving.text,
        grams: parseScannerServingAmount(_serving.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _sheetFrame(context, [
    SheetTitle(t.scannerManualTitle, subtitle: t.scannerManualSubtitle),
    const SizedBox(height: 16),
    _TextInput(controller: _barcode, hint: t.scannerBarcode, label: t.scannerBarcode),
    const SizedBox(height: 10),
    _TextInput(controller: _name, hint: t.scannerProductName, label: t.scannerProductName),
    const SizedBox(height: 10),
    _TextInput(controller: _serving, hint: t.scannerServingExample, label: t.scannerServingLabel),
    if (_error != null)
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text(
          _error!,
          style: AppTheme.f(12.5, weight: FontWeight.w600, color: context.gc.warn),
        ),
      ),
    const SizedBox(height: 18),
    PrimaryButton(label: t.save, onTap: _save),
  ]);
}
