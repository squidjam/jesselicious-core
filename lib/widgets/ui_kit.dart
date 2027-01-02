import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'rolling_text.dart';
import 'svg_icon.dart';

const kSheetRadius = 28.0;

BoxShadow neoCardShadow(GymColors gc, {Color? accent}) => BoxShadow(
  color: accent == null ? gc.cardShadow : accent.withValues(alpha: gc.isLight ? 1 : 0.28),
  offset: gc.isLight ? gc.cardShadowOffset : const Offset(0, 4),
  blurRadius: gc.isLight ? gc.cardShadowBlur : gc.cardShadowBlur,
);

BoxDecoration neoCardDecoration(
  GymColors gc, {
  Color? fill,
  Color? accentBorder,
  double? radius,
  bool dense = false,
  bool shadow = true,
}) => BoxDecoration(
  color: fill ?? gc.bgRaised,
  border: Border.all(
    color: accentBorder ?? gc.border.withValues(alpha: gc.isLight ? 1 : 0.16),
    width: dense ? gc.denseBorderWidth : gc.cardBorderWidth,
  ),
  borderRadius: BorderRadius.circular(radius ?? gc.cardRadius),
  boxShadow: shadow ? [neoCardShadow(gc, accent: accentBorder)] : null,
);

BoxDecoration sheetDecoration(GymColors gc) => BoxDecoration(
  color: gc.bgRaised,
  border: Border.all(
    color: gc.border.withValues(alpha: gc.isLight ? 1 : 0.22),
    width: gc.cardBorderWidth,
  ),
  borderRadius: const BorderRadius.vertical(top: Radius.circular(kSheetRadius)),
);

ShapeBorder sheetShape(GymColors gc) => RoundedRectangleBorder(
  side: BorderSide(
    color: gc.border.withValues(alpha: gc.isLight ? 1 : 0.22),
    width: gc.cardBorderWidth,
  ),
  borderRadius: const BorderRadius.vertical(top: Radius.circular(kSheetRadius)),
);

String brandIconAsset(GymColors gc) =>
    gc.isLight ? 'assets/icon/variants/light.webp' : 'assets/img/app_icon.png';

class BrandIcon extends StatelessWidget {
  const BrandIcon({
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.filterQuality = FilterQuality.medium,
  });

  final double? width;
  final double? height;
  final BoxFit fit;
  final FilterQuality filterQuality;

  @override
  Widget build(BuildContext context) => Image.asset(
        brandIconAsset(context.gc),
        width: width,
        height: height,
        fit: fit,
        filterQuality: filterQuality,
      );
}

class AppSheet extends StatelessWidget {
  const AppSheet({
    super.key,
    required this.children,
    this.maxHeight = 0.88,
    this.bottom = 28,
    this.scroll = true,
  });

  final List<Widget> children;
  final double maxHeight;
  final double bottom;
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [const SheetHandle(), const SizedBox(height: 16), ...children],
    );
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: media.size.height * maxHeight),
        padding: sheetPad(context, bottom: bottom),
        decoration: sheetDecoration(context.gc),
        child: scroll ? SheetScroll(child: column) : column,
      ),
    );
  }
}

class SheetScroll extends StatefulWidget {
  const SheetScroll({
    super.key,
    required this.child,
    this.controller,
    this.padding,
    this.physics,
    this.fade = 36,
  });

  final Widget child;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final double fade;

  @override
  State<SheetScroll> createState() => _SheetScrollState();
}

class _SheetScrollState extends State<SheetScroll> {
  ScrollController? _own;

  ScrollController get _scroll => widget.controller ?? (_own ??= ScrollController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScrollFade(
    controller: _scroll,
    fade: widget.fade,
    child: SingleChildScrollView(
      controller: _scroll,
      padding: widget.padding,
      physics: widget.physics,
      child: widget.child,
    ),
  );
}

class ScrollFade extends StatefulWidget {
  const ScrollFade({super.key, required this.child, this.controller, this.fade = 36});

  final Widget child;
  final ScrollController? controller;
  final double fade;

  @override
  State<ScrollFade> createState() => _ScrollFadeState();
}

class _ScrollFadeState extends State<ScrollFade> {
  double _top = 0;
  double _bottom = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = widget.controller;
      if (mounted &&
          controller != null &&
          controller.hasClients &&
          controller.positions.length == 1 &&
          controller.position.hasContentDimensions) {
        _measure(controller.position);
      }
    });
  }

  void _measure(ScrollMetrics metrics) {
    if (metrics.axis != Axis.vertical) return;
    final top = (metrics.pixels / widget.fade).clamp(0.0, 1.0);
    final bottom = ((metrics.maxScrollExtent - metrics.pixels) / widget.fade).clamp(0.0, 1.0);
    if ((top - _top).abs() < 0.01 && (bottom - _bottom).abs() < 0.01 && (bottom == 0) == (_bottom == 0))
      return;
    setState(() {
      _top = top;
      _bottom = bottom;
    });
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    if (notification.depth == 0) _measure(notification.metrics);
    return false;
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth == 0) _measure(notification.metrics);
    return false;
  }

  final _body = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final body = KeyedSubtree(
      key: _body,
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetrics,
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: RepaintBoundary(child: widget.child),
        ),
      ),
    );
    if (_top == 0 && _bottom == 0) return body;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) {
        final edge = (widget.fade / math.max(rect.height, 1)).clamp(0.0, 0.5);
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 1 - _top),
            Colors.white,
            Colors.white,
            Colors.white.withValues(alpha: 1 - _bottom),
          ],
          stops: [0, edge, 1 - edge, 1],
        ).createShader(rect);
      },
      child: body,
    );
  }
}

class FadedStrip extends StatefulWidget {
  const FadedStrip({super.key, required this.itemCount, required this.itemBuilder, this.gap = 12});

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double gap;

  @override
  State<FadedStrip> createState() => _FadedStripState();
}

class _FadedStripState extends State<FadedStrip> {
  static const _fade = 22.0;
  final _scroll = ScrollController();
  double _start = 0;
  double _end = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _update() {
    if (!mounted || !_scroll.hasClients) return;
    final position = _scroll.position;
    final start = (position.pixels / _fade).clamp(0.0, 1.0);
    final end = ((position.maxScrollExtent - position.pixels) / _fade).clamp(0.0, 1.0);
    if (start == _start && end == _end) return;
    setState(() {
      _start = start;
      _end = end;
    });
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) {
        final edge = (_fade / rect.width).clamp(0.0, 0.5);
        final left = rtl ? _end : _start;
        final right = rtl ? _start : _end;
        return LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 1 - left),
            Colors.white,
            Colors.white,
            Colors.white.withValues(alpha: 1 - right),
          ],
          stops: [0, edge, 1 - edge, 1],
        ).createShader(rect);
      },
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (_) {
          _update();
          return false;
        },
        child: ListView.separated(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.only(end: 6),
          itemCount: widget.itemCount,
          separatorBuilder: (_, _) => SizedBox(width: widget.gap),
          itemBuilder: widget.itemBuilder,
        ),
      ),
    );
  }
}

class FloatingActions extends StatelessWidget {
  const FloatingActions({super.key, required this.child, required this.actions, this.fade = 56});

  final Widget child;
  final Widget actions;
  final double fade;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return Stack(
      children: [
        child,
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IgnorePointer(
                child: Container(
                  height: fade,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [gc.bgRaised.withValues(alpha: 0), gc.bgRaised.withValues(alpha: 0.92)],
                    ),
                  ),
                ),
              ),
              ColoredBox(color: gc.bgRaised.withValues(alpha: 0.92), child: actions),
            ],
          ),
        ),
      ],
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: kickerStyle(context.gc, color: color),
  );
}

TextStyle kickerStyle(GymColors gc, {Color? color}) =>
    AppTheme.f(10.5, weight: FontWeight.w700, color: color ?? gc.textTertiary, letterSpacing: 1.4);

class Ltr extends StatelessWidget {
  const Ltr({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Directionality(textDirection: TextDirection.ltr, child: child);
}

class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 22,
    this.borderColor,
    this.color,
    this.clip = false,
    this.border = true,
    this.shadow = true,
    this.dense = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? borderColor;
  final Color? color;
  final bool clip;
  final bool border;
  final bool shadow;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final edge = border
        ? Border.all(
            color: borderColor ?? gc.border.withValues(alpha: gc.isLight ? 1 : 0.16),
            width: dense ? gc.denseBorderWidth : gc.cardBorderWidth,
          )
        : null;
    final shape = BorderRadius.circular(radius);
    if (clip && edge != null) {
      return DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(border: edge, borderRadius: shape),
        child: ClipRRect(
          borderRadius: shape,
          child: ColoredBox(
            color: color ?? gc.bgRaised,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
    }
    return Container(
      padding: padding,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: edge == null && !shadow
          ? BoxDecoration(color: color ?? gc.bgRaised, borderRadius: shape)
          : BoxDecoration(
              color: color ?? gc.bgRaised,
              border: edge,
              borderRadius: shape,
              boxShadow: shadow ? [neoCardShadow(gc, accent: borderColor)] : null,
            ),
      child: child,
    );
  }
}

EdgeInsets sheetPad(BuildContext context, {double bottom = 28}) =>
    EdgeInsets.fromLTRB(20, 12, 20, bottom + MediaQuery.paddingOf(context).bottom);

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.color,
    this.focusNode,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final Color? color;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return Container(
      height: 48,
      padding: const EdgeInsets.only(left: 16, right: 6),
      decoration: BoxDecoration(color: color ?? gc.bgRaised, borderRadius: BorderRadius.circular(100)),
      child: Row(
        children: [
          SvgPathIcon(Ic.search, size: 16, color: gc.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              focusNode: focusNode,
              controller: controller,
              onChanged: onChanged,
              style: AppTheme.f(14, weight: FontWeight.w500, color: gc.text),
              cursorColor: gc.teal,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: AppTheme.f(14, weight: FontWeight.w500, color: gc.textSecondary),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox(width: 10)
                : Semantics(
                    button: true,
                    label: MaterialLocalizations.of(context).deleteButtonTooltip,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        controller.clear();
                        onChanged('');
                      },
                      child: SizedBox(
                        width: 40,
                        height: 48,
                        child: Center(
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(color: gc.bgRaised2, shape: BoxShape.circle),
                            child: Center(child: SvgPathIcon(Ic.close, size: 10, color: gc.textSecondary)),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class TinySwitch extends StatelessWidget {
  const TinySwitch({super.key, required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedContainer(
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 140),
      width: 44,
      height: 26,
      padding: const EdgeInsets.all(3),
      alignment: on ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: on ? gc.teal : gc.bgRaised2,
        borderRadius: BorderRadius.circular(gc.pillRadius),
        border: Border.all(color: on ? gc.teal : gc.border, width: gc.denseBorderWidth),
        boxShadow: gc.isLight ? [neoCardShadow(gc)] : null,
      ),
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(color: on ? gc.onTeal : gc.textTertiary, shape: BoxShape.circle),
      ),
    );
  }
}

class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.scale = 0.965,
    this.onLongPress,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final tap = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: reduceMotion
            ? Duration.zero
            : _down
            ? context.gc.pressInDuration
            : context.gc.pressOutDuration,
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
    if (!kIsWeb || widget.onTap == null) return tap;
    return MouseRegion(cursor: SystemMouseCursors.click, child: tap);
  }
}

class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.highlight = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: highlight ? gc.tealSoft : gc.bgRaised2,
          borderRadius: BorderRadius.circular(gc.pillRadius),
          border: Border.all(
            color: highlight ? gc.teal : gc.border.withValues(alpha: gc.isLight ? 1 : 0.18),
            width: gc.denseBorderWidth,
          ),
          boxShadow: gc.isLight ? [neoCardShadow(gc)] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: gc.teal),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                titleCase(label),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.f(13.5, weight: FontWeight.w700, color: highlight ? gc.teal : gc.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LinkButton extends StatelessWidget {
  const LinkButton(this.label, {super.key, required this.onTap, this.color, this.size = 13});

  final String label;
  final VoidCallback onTap;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Pressable(
      onTap: onTap,
      scale: 0.94,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTheme.f(size, weight: FontWeight.w700, color: color ?? context.gc.teal, height: 1.25),
            ),
          ),
        ),
      ),
    ),
  );
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key, this.color, this.margin});

  final Color? color;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 40,
      height: 4,
      margin: margin,
      decoration: BoxDecoration(color: color ?? context.gc.bgRaised2, borderRadius: BorderRadius.circular(2)),
    ),
  );
}

class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key, this.subtitle});

  final String text;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: AppTheme.f(19, weight: FontWeight.w800, color: gc.text, height: 1.2),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 5),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: AppTheme.f(13, weight: FontWeight.w500, color: gc.textSecondary, height: 1.35),
          ),
        ],
      ],
    );
  }
}

class OptionItem {
  const OptionItem(
    this.label, {
    required this.onTap,
    this.icon,
    this.leading,
    this.detail,
    this.selected = false,
    this.danger = false,
    this.trailing,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Widget? leading;
  final String? detail;
  final bool selected;
  final bool danger;
  final Widget? trailing;
}

class OptionGroup extends StatelessWidget {
  const OptionGroup(this.items, {super.key, this.scroll = false, this.keyboard = false});

  final List<OptionItem> items;
  final bool scroll;
  final bool keyboard;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final divider = Divider(height: 1, thickness: 1, indent: 16, endIndent: 16, color: gc.border);
    final list = ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: items.length,
      separatorBuilder: (_, _) => divider,
      itemBuilder: (_, i) => _OptionRow(items[i], keyboard: keyboard),
    );
    final Widget body = scroll
        ? (keyboard ? ScrollFade(child: list) : list)
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) divider,
                _OptionRow(items[i], keyboard: keyboard),
              ],
            ],
          );
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: ColoredBox(color: gc.bgRaised2, child: body),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow(this.o, {required this.keyboard});

  final OptionItem o;
  final bool keyboard;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final tone = o.danger ? gc.danger : (o.selected ? gc.teal : gc.text);
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 50),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: o.detail == null ? 0 : 11),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: o.danger ? gc.danger.withValues(alpha: gc.isLight ? 0.08 : 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
            if (o.leading != null) ...[
              o.leading!,
              const SizedBox(width: 12),
            ] else if (o.icon != null) ...[
              Icon(o.icon, size: 19, color: o.danger ? gc.danger : (o.selected ? gc.teal : gc.textSecondary)),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    o.label,
                    style: AppTheme.f(
                      14.5,
                      weight: o.selected ? FontWeight.w800 : FontWeight.w600,
                      color: tone,
                    ),
                  ),
                  if (o.detail != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      o.detail!,
                      style: AppTheme.f(12, weight: FontWeight.w500, color: gc.textSecondary, height: 1.3),
                    ),
                  ],
                ],
              ),
            ),
            if (o.selected) ...[
              const SizedBox(width: 10),
              Icon(PhosphorIconsFill.checkCircle, size: 18, color: gc.teal),
            ],
            if (o.trailing != null) ...[const SizedBox(width: 6), o.trailing!],
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: o.selected,
      child: keyboard
          ? Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: o.onTap,
                focusColor: gc.mutedFill,
                hoverColor: gc.mutedFill,
                highlightColor: gc.mutedFill,
                splashColor: gc.border,
                child: row,
              ),
            )
          : GestureDetector(behavior: HitTestBehavior.opaque, onTap: o.onTap, child: row),
    );
  }
}

class RoundAction extends StatelessWidget {
  const RoundAction({
    super.key,
    required this.child,
    required this.onTap,
    this.label,
    this.size = 36,
    this.filled = false,
  });

  final Widget child;
  final VoidCallback onTap;
  final String? label;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final button = Pressable(
      onTap: onTap,
      scale: 0.9,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: filled ? gc.magenta : gc.bgRaised,
          shape: BoxShape.circle,
          border: Border.all(color: filled ? gc.magentaDeep : gc.border, width: gc.denseBorderWidth),
          boxShadow: filled || gc.isLight ? [neoCardShadow(gc, accent: filled ? gc.magenta : null)] : null,
        ),
        child: Center(child: child),
      ),
    );
    return label == null ? button : Semantics(button: true, label: label, child: button);
  }
}

class RoundBtn extends StatelessWidget {
  const RoundBtn({super.key, required this.icon, required this.onTap, this.iconColor});
  final List<IconPath> icon;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) => RoundAction(
    onTap: onTap,
    child: SvgPathIcon(icon, size: 16, color: iconColor ?? context.gc.text),
  );
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.subtitle,
    this.titleSize = 20,
    this.titleSpacing = 2,
    this.actions = const [],
    this.badge,
  });

  final String title;
  final VoidCallback onBack;
  final Widget? badge;
  final String? subtitle;
  final double titleSize;
  final double titleSpacing;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return Row(
      children: [
        RoundBtn(icon: Ic.chevronLeft, onTap: onBack),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (badge == null)
                ScreenTitle(title, size: titleSize, spacing: titleSpacing)
              else
                Row(
                  children: [
                    Flexible(
                      child: ScreenTitle(title, size: titleSize, spacing: titleSpacing),
                    ),
                    const SizedBox(width: 8),
                    badge!,
                  ],
                ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: AppTheme.f(12.5, weight: FontWeight.w500, color: gc.textSecondary),
                ),
              ],
            ],
          ),
        ),
        ...actions,
      ],
    );
  }
}

class BetaTag extends StatelessWidget {
  const BetaTag(this.label, {super.key, this.small = false});

  final String label;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final tone = context.gc.bg.computeLuminance() < 0.5 ? const Color(0xFFD08CF2) : const Color(0xFF9333C4);
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(small ? 5 : 6, small ? 2 : 3, small ? 6 : 7, small ? 2 : 3),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(gc.pillRadius),
        border: Border.all(color: tone.withValues(alpha: 0.5), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(PhosphorIconsFill.flask, size: small ? 9 : 10.5, color: tone),
          const SizedBox(width: 3),
          Text(
            label.toUpperCase(),
            style: AppTheme.f(
              small ? 8.5 : 9.5,
              weight: FontWeight.w800,
              color: tone,
              letterSpacing: 1.1,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

String sentenceCase(String s) {
  if (s.isEmpty || s != s.toUpperCase() || s == s.toLowerCase()) return s;
  return s[0] + s.substring(1).toLowerCase();
}

ReorderItemProxyDecorator liftedRow(double radius) =>
    (child, _, animation) => AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, kid) {
        final t = Curves.easeOutCubic.transform(animation.value);
        return Transform.scale(
          scale: 1 + 0.03 * t,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35 * t),
                  blurRadius: 18 * t,
                  offset: Offset(0, 8 * t),
                ),
              ],
            ),
            child: Material(type: MaterialType.transparency, child: kid),
          ),
        );
      },
    );

void reorderPicked(int _) => HapticFeedback.selectionClick();

void reorderDropped(int _) => HapticFeedback.lightImpact();

class FitText extends StatelessWidget {
  const FitText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, maxLines: 1, style: style),
  );
}

String titleCase(String s) {
  if (s.isEmpty || s != s.toUpperCase()) return s;
  if (s.length <= 3 && !s.contains(' ')) return s;
  if (RegExp(r'[0-9]').hasMatch(s)) return s;
  return s[0] + s.substring(1).toLowerCase();
}

class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key, this.size = 22, this.spacing = 2});
  final String text;
  final double size;
  final double spacing;
  @override
  Widget build(BuildContext context) => MarqueeText(
    titleCase(text),
    style: AppTheme.f(size, weight: FontWeight.w800, color: context.gc.text),
  );
}

class MarqueeText extends StatefulWidget {
  const MarqueeText(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText> with SingleTickerProviderStateMixin {
  static const _gap = 48.0;
  static const _speed = 38.0;
  static const _holdMs = 1600;

  late final AnimationController _c;
  double _run = 0;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this);
  }

  int get _scrollMs => (_run / _speed * 1000).round();

  void _sync(double run, bool still) {
    if (run == _run) return;
    _run = run;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _run != run) return;
      if (run == 0) {
        _c.stop();
        _c.value = 0;
        return;
      }
      _c.duration = Duration(milliseconds: _holdMs + _scrollMs);
      _c.value = 0;
      if (!_paused && !still) _c.repeat();
    });
  }

  void _toggle() {
    setState(() => _paused = !_paused);
    if (_paused) {
      _c.stop();
    } else {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final tp = TextPainter(
          text: TextSpan(text: widget.text, style: widget.style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final fits = tp.width <= box.maxWidth;
        _sync(fits ? 0 : tp.width + _gap, MediaQuery.disableAnimationsOf(context));
        final plain = Text(widget.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: widget.style);
        if (fits) return plain;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _toggle,
          child: SizedBox(
            width: box.maxWidth,
            height: tp.height,
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, child) {
                  final total = _holdMs + _scrollMs;
                  final ms = _c.value * total;
                  final dx = ms <= _holdMs ? 0.0 : (ms - _holdMs) / _scrollMs * _run;
                  return Transform.translate(offset: Offset(rtl ? dx : -dx, 0), child: child);
                },
                child: OverflowBox(
                  alignment: rtl ? Alignment.centerRight : Alignment.centerLeft,
                  maxWidth: double.infinity,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(widget.text, maxLines: 1, softWrap: false, style: widget.style),
                      const SizedBox(width: _gap),
                      Text(widget.text, maxLines: 1, softWrap: false, style: widget.style),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key, required this.color, this.size = 12, this.spacing = 3});
  final String text;
  final Color color;
  final double size;
  final double spacing;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTheme.f(size, weight: FontWeight.w600, color: color, letterSpacing: spacing),
  );
}

class StepperControl extends StatelessWidget {
  const StepperControl({
    super.key,
    required this.value,
    required this.onDec,
    required this.onInc,
    this.onEdit,
    this.onLongPress,
    this.minWidth = 70,
    this.btnSize = 30,
    this.gap = 14,
    this.fontSize = 16,
    this.btnRadius = 8,
  });

  final String value;
  final VoidCallback onDec;
  final VoidCallback onInc;
  final VoidCallback? onEdit;
  final VoidCallback? onLongPress;
  final double minWidth;
  final double btnSize;
  final double gap;
  final double fontSize;
  final double btnRadius;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    Widget btn(String glyph, VoidCallback onTap) => GestureDetector(
      onTap: onTap,
      child: Container(
        width: btnSize,
        height: btnSize,
        decoration: BoxDecoration(color: gc.bgRaised2, borderRadius: BorderRadius.circular(btnRadius)),
        alignment: Alignment.center,
        child: Text(
          glyph,
          style: TextStyle(color: gc.text, fontSize: fontSize + 2, height: 1, fontWeight: FontWeight.w500),
        ),
      ),
    );
    Widget label = Container(
      constraints: BoxConstraints(minWidth: minWidth),
      alignment: Alignment.center,
      child: RollingText(
        value,
        style: AppTheme.f(fontSize, weight: FontWeight.w700, color: gc.text),
      ),
    );
    if (onEdit != null) {
      label = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onEdit,
        onLongPress: onLongPress,
        child: label,
      );
    }
    return Ltr(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn('–', onDec),
          SizedBox(width: gap),
          label,
          SizedBox(width: gap),
          btn('+', onInc),
        ],
      ),
    );
  }
}

class ToolRow extends StatelessWidget {
  const ToolRow({super.key, required this.label, required this.control});
  final String label;
  final Widget control;
  @override
  Widget build(BuildContext context) {
    return SoftCard(
      radius: 22,
      borderColor: Colors.transparent,
      padding: EdgeInsets.zero,
      child: _line(context),
    );
  }

  Widget _line(BuildContext context) {
    final gc = context.gc;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: LayoutBuilder(
          builder: (context, box) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  sentenceCase(label),
                  style: AppTheme.f(14.5, weight: FontWeight.w500, color: gc.text),
                ),
              ),
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: math.max(0.0, box.maxWidth - 84)),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: control,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ToolGroup extends StatelessWidget {
  const ToolGroup(this.rows, {super.key});

  final List<ToolRow> rows;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: neoCardDecoration(gc, radius: 20),
      child: ColoredBox(
        color: Colors.transparent,
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: gc.border.withValues(alpha: gc.isLight ? 0.24 : 0.16),
                ),
              rows[i]._line(context),
            ],
          ],
        ),
      ),
    );
  }
}

class SegOption {
  const SegOption(this.label, this.selected, this.onTap);
  final String label;
  final bool selected;
  final VoidCallback onTap;
}

class SegToggle extends StatelessWidget {
  const SegToggle(this.options, {super.key, this.hPad = 14, this.vPad = 7, this.fontSize = 12});
  final List<SegOption> options;
  final double hPad;
  final double vPad;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final picked = options.indexWhere((o) => o.selected);
    const motion = Duration(milliseconds: 320);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: gc.bgRaised2,
        borderRadius: BorderRadius.circular(gc.pillRadius),
        border: Border.all(color: gc.border, width: gc.denseBorderWidth),
        boxShadow: gc.isLight ? [neoCardShadow(gc)] : null,
      ),
      child: IntrinsicWidth(
        child: Stack(
          children: [
            if (picked >= 0)
              Positioned.fill(
                child: AnimatedAlign(
                  duration: motion,
                  curve: Curves.easeOutCubic,
                  alignment: Alignment(options.length < 2 ? 0 : -1 + 2 * picked / (options.length - 1), 0),
                  child: FractionallySizedBox(
                    widthFactor: 1 / options.length,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: gc.teal,
                        borderRadius: BorderRadius.circular(gc.pillRadius),
                        border: Border.all(color: gc.onTeal, width: gc.denseBorderWidth),
                      ),
                    ),
                  ),
                ),
              ),
            Row(
              children: [
                for (final o in options)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (!o.selected) HapticFeedback.selectionClick();
                        o.onTap();
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
                        child: AnimatedDefaultTextStyle(
                          duration: motion,
                          curve: Curves.easeOutCubic,
                          textAlign: TextAlign.center,
                          style: AppTheme.f(
                            fontSize,
                            weight: FontWeight.w600,
                            color: o.selected ? gc.onTeal : gc.textSecondary,
                          ),
                          child: Text(o.label, maxLines: 1, softWrap: false),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DashedRail extends StatelessWidget {
  const DashedRail({super.key, required this.color, this.dash = 4, this.gap = 5, this.thickness = 1.6});

  final Color color;
  final double dash;
  final double gap;
  final double thickness;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: thickness,
      child: CustomPaint(size: Size.infinite, painter: _DashPainter(color, dash, gap, thickness)),
    ),
  );
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color, this.dash, this.gap, this.thickness);
  final Color color;
  final double dash, gap, thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    for (double y = 0; y < size.height; y += dash + gap) {
      canvas.drawLine(Offset(size.width / 2, y), Offset(size.width / 2, math.min(y + dash, size.height)), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter o) => o.color != color || o.dash != dash || o.gap != gap;
}

class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    required this.bg,
    required this.fg,
    required this.onTap,
    this.hPad = 14,
    this.vPad = 8,
    this.fontSize = 13,
    this.icon,
    this.onLongPress,
  });
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;
  final double hPad;
  final double vPad;
  final double fontSize;
  final IconData? icon;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final text = Text(
      titleCase(label),
      style: AppTheme.f(fontSize, weight: FontWeight.w600, color: fg),
    );
    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      scale: 0.94,
      child: Container(
        padding: EdgeInsetsDirectional.fromSTEB(
          (icon == null ? hPad : hPad - 3) - gc.denseBorderWidth,
          vPad - gc.denseBorderWidth,
          hPad - gc.denseBorderWidth,
          vPad - gc.denseBorderWidth,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(gc.pillRadius),
          border: Border.all(
            color: gc.border.withValues(alpha: gc.isLight ? 1 : 0.2),
            width: gc.denseBorderWidth,
          ),
          boxShadow: gc.isLight ? [neoCardShadow(gc)] : null,
        ),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: icon == null
              ? text
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: fontSize - 1, color: fg.withValues(alpha: 0.75)),
                    const SizedBox(width: 5),
                    text,
                  ],
                ),
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.bg,
    this.fg,
    this.height = 52,
    this.icon,
  });
  final String label;
  final VoidCallback? onTap;
  final Color? bg;
  final Color? fg;
  final double height;
  final List<IconPath>? icon;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final f = fg ?? gc.onMagenta;
    return Pressable(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: bg ?? gc.magenta,
          borderRadius: BorderRadius.circular(gc.pillRadius),
          border: Border.all(color: gc.border, width: gc.cardBorderWidth),
          boxShadow: [
            if (gc.isLight)
              neoCardShadow(gc)
            else
              BoxShadow(
                color: (bg ?? gc.magenta).withValues(alpha: 0.38),
                blurRadius: gc.cardShadowBlur,
                offset: gc.cardShadowOffset,
              ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[SvgPathIcon(icon!, size: 15, color: f), const SizedBox(width: 9)],
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  titleCase(label),
                  maxLines: 1,
                  style: AppTheme.f(15.5, weight: FontWeight.w700, color: f, letterSpacing: 0.2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FavoriteStar extends StatelessWidget {
  const FavoriteStar({super.key, required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return SizedBox(
      width: 18,
      height: 18,
      child: Stack(
        children: [
          if (on)
            SvgPathIcon(
              const [
                IconPath(
                  'M12 2l3.09 6.26L22 9.27l-5 4.87L18.18 21 12 17.77 5.82 21 7 14.14l-5-4.87 6.91-1.01z',
                  fill: true,
                ),
              ],
              size: 18,
              color: gc.teal,
            ),
          SvgPathIcon(Ic.star, size: 18, color: on ? gc.teal : gc.textSecondary),
        ],
      ),
    );
  }
}
