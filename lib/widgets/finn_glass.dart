import 'package:flutter/material.dart';
import '../theme/finn_tokens.dart';

/// "Shisha" navigatsiya to'plami (dizayn: finn-mobile-glass.html).
///
///  • [FinnGlassDock] — pastki menyu: bitta panelda bo'limlar, faol bo'lim
///    kengayib nomini ko'rsatadi, "linza" unga sirg'alib boradi. Yonida
///    alohida dumaloq tugma (bildirishnomalar, soni bilan).
///  • [FinnSeg] — sahifa ichidagi tablar (och linza yoki to'q "pill").
///  • [FinnGlow] — tungi rejimdagi xira yorug'lik foni.
///
/// BackdropFilter ATAYLAB yo'q: MIUI qurilmalarda ustma-ust "ghost" chizadi.
/// Shisha taassuroti deyarli zich panel + yorug' chekka bilan beriladi.

bool _isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

class FinnDockItem {
  const FinnDockItem(this.index, this.icon, this.label);

  /// HomeShell IndexedStack'dagi tab raqami.
  final int index;
  final IconData icon;
  final String label;
}

class FinnGlassDock extends StatelessWidget {
  const FinnGlassDock({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    required this.orbIndex,
    required this.orbIcon,
    required this.orbLabel,
    this.badge = 0,
  });

  final List<FinnDockItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final int orbIndex;
  final IconData orbIcon;
  final String orbLabel;
  final int badge;

  static const double height = 62;
  static const double _pad = 7;
  static const double _item = 46;
  static const double _gap = 2;
  static const Duration _dur = Duration(milliseconds: 520);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dark = _isDark(context);
    final inset = MediaQuery.of(context).padding.bottom;
    final edge = dark ? const Color(0x29FFFFFF) : t.line;
    final shadow = [
      BoxShadow(
        color: Colors.black.withValues(alpha: dark ? .34 : .12),
        blurRadius: 30,
        offset: const Offset(0, 14),
      ),
    ];
    final active = items.indexWhere((e) => e.index == index);
    final orbOn = index == orbIndex;

    return Padding(
      padding: EdgeInsets.only(left: 14, right: 14, bottom: 18 + inset),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: t.glass,
                borderRadius: BorderRadius.circular(height / 2),
                border: Border.all(color: edge),
                boxShadow: shadow,
              ),
              child: LayoutBuilder(builder: (context, box) {
                final n = items.length;
                final wide = (box.maxWidth - _pad * 2 - (n - 1) * (_item + _gap))
                    .clamp(_item, 400.0)
                    .toDouble();
                return Stack(
                  children: [
                    // linza
                    AnimatedPositioned(
                      duration: _dur,
                      curve: FinnTokens.bead,
                      left: _pad + (active < 0 ? 0 : active) * (_item + _gap),
                      top: _pad,
                      width: wide,
                      height: height - _pad * 2 - 2,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 220),
                        opacity: active < 0 ? 0 : 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: t.ink.withValues(alpha: dark ? .15 : .07),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                                color: t.ink.withValues(alpha: dark ? .26 : .08)),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: _pad),
                      child: Row(
                        children: [
                          for (var i = 0; i < n; i++) ...[
                            if (i > 0) const SizedBox(width: _gap),
                            _DockBtn(
                              item: items[i],
                              on: i == active,
                              width: i == active ? wide : _item,
                              onTap: () => onChanged(items[i].index),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(width: 10),
          // alohida dumaloq tugma
          Semantics(
            button: true,
            label: orbLabel,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(orbIndex),
              child: SizedBox(
                width: height,
                height: height,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: FinnTokens.ease,
                      decoration: BoxDecoration(
                        color: orbOn ? t.ink : t.glass,
                        shape: BoxShape.circle,
                        border: Border.all(color: orbOn ? t.ink : edge),
                        boxShadow: shadow,
                      ),
                      alignment: Alignment.center,
                      child: Icon(orbIcon,
                          size: 24, color: orbOn ? t.bg : t.ink),
                    ),
                    if (badge > 0)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 19),
                          height: 19,
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: t.red,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: t.bg, width: 2),
                          ),
                          child: Text(
                            badge > 9 ? '9+' : '$badge',
                            style: FinnText.navLabel(Colors.white).copyWith(
                                fontSize: 10, height: 1, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DockBtn extends StatelessWidget {
  const _DockBtn({
    required this.item,
    required this.on,
    required this.width,
    required this.onTap,
  });

  final FinnDockItem item;
  final bool on;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: on,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 420),
          curve: FinnTokens.ease,
          width: width,
          height: FinnGlassDock.height,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: on
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(item.icon, size: 21, color: t.ink),
                      const SizedBox(width: 7),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 380),
                        curve: FinnTokens.ease,
                        builder: (_, v, child) =>
                            Opacity(opacity: v, child: child),
                        child: Text(
                          item.label,
                          maxLines: 1,
                          softWrap: false,
                          style: FinnText.navLabel(t.ink).copyWith(
                              fontSize: 13,
                              height: 1.1,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                )
              : Icon(item.icon, size: 21, color: t.ink3),
        ),
      ),
    );
  }
}

/// Sahifa ichidagi tablar. [solid] = to'q "pill" (video 2-variant),
/// aks holda och linza (1-variant).
class FinnSegItem {
  const FinnSegItem(this.label, {this.count, this.dot});
  final String label;
  final int? count;
  final Color? dot;
}

class FinnSeg extends StatelessWidget {
  const FinnSeg({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    this.solid = false,
  });

  final List<FinnSegItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dark = _isDark(context);
    final n = items.length;
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.line),
        boxShadow: t.sh,
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 480),
            curve: FinnTokens.bead,
            alignment: Alignment(n <= 1 ? 0 : -1 + 2 * index / (n - 1), 0),
            child: FractionallySizedBox(
              widthFactor: 1 / n,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: solid
                      ? t.ink
                      : t.ink.withValues(alpha: dark ? .14 : .07),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: solid
                          ? t.ink
                          : t.ink.withValues(alpha: dark ? .24 : .08)),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < n; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == index,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(i),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _label(t, items[i], i == index),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _label(FinnTokens t, FinnSegItem it, bool on) {
    final fg = on ? (solid ? t.bg : t.ink) : t.ink3;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (it.dot != null) ...[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: it.dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
        ],
        Text(
          it.label,
          maxLines: 1,
          softWrap: false,
          style: FinnText.chip(fg).copyWith(fontWeight: FontWeight.w600),
        ),
        if (it.count != null) ...[
          const SizedBox(width: 5),
          Text('${it.count}',
              style: FinnText.chip(fg.withValues(alpha: on ? .7 : .8))),
        ],
      ],
    );
  }
}

/// Tungi rejim foni: uchta xira yorug'lik manbai. Yorug' rejimda hech narsa
/// chizmaydi (fon tekis qoladi).
class FinnGlow extends StatelessWidget {
  const FinnGlow({super.key});

  @override
  Widget build(BuildContext context) {
    if (!_isDark(context)) return const SizedBox.shrink();
    final t = context.tokens;
    Widget orb(Alignment a, Color c, double r) => DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: a,
              radius: r,
              colors: [c, c.withValues(alpha: 0)],
              stops: const [0, 1],
            ),
          ),
          child: const SizedBox.expand(),
        );
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          orb(const Alignment(-1.1, -1.05), t.blue.withValues(alpha: .42), .95),
          orb(const Alignment(1.25, -.5), t.cyan.withValues(alpha: .2), .8),
          orb(const Alignment(-.2, 1.2), t.purple.withValues(alpha: .28), .9),
        ],
      ),
    );
  }
}
