part of '../nutrition_screen.dart';

Future<void> showGrocerySheet(BuildContext context) => _sheet<void>(context, (_) => const _GrocerySheet());

class _GrocerySheet extends StatefulWidget {
  const _GrocerySheet();

  @override
  State<_GrocerySheet> createState() => _GrocerySheetState();
}

class _GrocerySheetState extends State<_GrocerySheet> {
  final _checked = <String>{};
  late final List<GroceryItem> _items = groceryForPlans(groceryWeekPlans());

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final remaining = _items.where((item) => !_checked.contains(item.key)).toList();
    final grouped = <FoodCat?, List<GroceryItem>>{};
    for (final item in _items) {
      (grouped[item.category] ??= []).add(item);
    }
    return _sheetFrame(context, [
      SheetTitle(
        t.groceryListTitle,
        subtitle: t.groceryListSubtitle(groceryWeekPlans().length, remaining.length),
      ),
      const SizedBox(height: 16),
      if (_items.isEmpty)
        SoftCard(
          radius: 18,
          child: Text(
            t.groceryListEmpty,
            textAlign: TextAlign.center,
            style: AppTheme.f(13, color: gc.textSecondary, height: 1.4),
          ),
        )
      else
        for (final entry in grouped.entries) ...[
          Text(
            entry.key == null ? t.groceryOther : catName(entry.key!).toUpperCase(),
            style: AppTheme.f(10.5, weight: FontWeight.w700, color: gc.textTertiary, letterSpacing: 1.2),
          ),
          const SizedBox(height: 8),
          for (final item in entry.value) ...[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() {
                if (!_checked.remove(item.key)) _checked.add(item.key);
              }),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _checked.contains(item.key) ? PhosphorIconsFill.checkCircle : PhosphorIconsRegular.circle,
                    color: _checked.contains(item.key) ? gc.teal : gc.textTertiary,
                    size: 21,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style:
                              AppTheme.f(
                                14,
                                weight: FontWeight.w600,
                                color: gc.text.withValues(alpha: _checked.contains(item.key) ? .45 : 1),
                              ).copyWith(
                                decoration: _checked.contains(item.key) ? TextDecoration.lineThrough : null,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(_groceryAmount(item), style: AppTheme.f(12, color: gc.textTertiary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
        ],
      if (_checked.isNotEmpty) ...[
        const SizedBox(height: 8),
        GhostButton(
          label: t.groceryClearChecked,
          icon: PhosphorIconsRegular.arrowCounterClockwise,
          onTap: () => setState(_checked.clear),
        ),
      ],
    ]);
  }

  String _groceryAmount(GroceryItem item) {
    if (item.rawGrams > 0) {
      final raw = _amount(item.rawGrams, item.liquid);
      if (item.cookedGrams <= 0) return raw;
      return t.groceryRawCooked(raw, _amount(item.cookedGrams, item.liquid));
    }
    return t.groceryPortions(item.portions);
  }
}
