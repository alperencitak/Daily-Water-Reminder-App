import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'icons.dart';
import 'theme.dart';

/// Pages stop growing here, so lines stay readable on tablets.
const maxPageWidth = 560.0;

/// Around the content of a tab; ends above the floating navigation.
EdgeInsets tabPadding(BuildContext context) =>
    EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.paddingOf(context).bottom + 20);

/// A trace of the night sky at the top of a page.
class AuroraWash extends StatelessWidget {
  const AuroraWash({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _WashPainter(dark: context.isDark),
    child: child,
  );
}

class _WashPainter extends CustomPainter {
  const _WashPainter({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    void light(Offset at, double radius, Color color) => canvas.drawCircle(
      at,
      radius,
      Paint()
        ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: at, radius: radius)),
    );
    final w = size.width;
    light(
      Offset(w * 0.92, -30),
      w * 0.95,
      dark ? const Color(0x5C3F55F5) : const Color(0x80A9B9FF),
    );
    light(
      Offset(w * 0.02, 40),
      w * 0.75,
      dark ? const Color(0x387A45EE) : const Color(0x73D8C4FF),
    );
  }

  @override
  bool shouldRepaint(_WashPainter old) => old.dark != dark;
}

/// Standard card surface.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? context.colors.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
    return onTap == null
        ? card
        : Pressable(onTap: onTap, scale: 0.985, child: card);
  }
}

/// Shrinks a little while pressed, used by every tappable piece of custom UI.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.96,
    this.label,
    this.selected,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;

  /// Read by screen readers instead of the content.
  final String? label;
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.label,
      excludeSemantics: widget.label != null,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapCancel: () => _set(false),
        onTapUp: enabled ? (_) => _set(false) : null,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: enabled ? 1 : 0.45,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Full-width primary action.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.busy = false,
    this.color,
    this.onColor,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool busy;
  final Color? color;
  final Color? onColor;

  @override
  Widget build(BuildContext context) {
    final fg = onColor ?? Colors.white;
    return Pressable(
      onTap: busy ? null : onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          gradient: color == null ? NightSky.line : null,
          borderRadius: BorderRadius.circular(20),
          boxShadow: color == null && onTap != null ? NightSky.glow : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy)
              SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
              )
            else ...[
              if (icon != null) ...[
                Icon(icon, color: fg, size: 20),
                const SizedBox(width: 9),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: geist(17, 600, color: fg),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Small secondary action.
class SoftButton extends StatelessWidget {
  const SoftButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color,
    this.onColor,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? color;
  final Color? onColor;

  /// Takes the full width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = onColor ?? c.ink;
    return Pressable(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color ?? c.fill,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: geist(15, 600, color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round icon button with a full-size touch target.
class CircleButton extends StatelessWidget {
  const CircleButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.onColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final Color? onColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      label: label,
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color ?? c.fill,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 21, color: onColor ?? c.ink),
      ),
    );
  }
}

/// Large title at the top of a tab, with an optional trailing widget.
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: geist(32, 600, color: c.ink, height: 1.1),
                  ),
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      subtitle!,
                      style: geist(16, 400, color: c.muted, height: 1.35),
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Small heading above a group of cards.
class GroupTitle extends StatelessWidget {
  const GroupTitle(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 26, 4, 12),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: geist(19, 600, color: context.colors.ink),
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Heading inside a card.
class CardTitle extends StatelessWidget {
  const CardTitle(this.title, {super.key, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: geist(17, 600, color: c.ink)),
              ),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    subtitle!,
                    style: geist(14, 400, color: c.muted, height: 1.35),
                  ),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 12), trailing!],
      ],
    );
  }
}

/// Icon on a soft tile of its own colour.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.color, this.size = 42});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tint = color ?? c.accent;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: context.isDark ? 0.18 : 0.11),
        borderRadius: BorderRadius.circular(size * 0.31),
      ),
      child: Icon(icon, size: size * 0.5, color: onTint(context, tint)),
    );
  }
}

/// [tint] made readable as text or icon on the current theme.
Color onTint(BuildContext context, Color tint) => context.isDark
    ? Color.lerp(tint, Colors.white, 0.35)!
    : Color.lerp(tint, Colors.black, 0.12)!;

/// One line of a settings-like list.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.icon,
    this.iconColor,
    this.subtitle,
    this.value,
    this.trailing,
    this.tag,
    this.onTap,
    this.danger = false,
  });

  final String title;

  /// Next to the title.
  final Widget? tag;
  final IconData? icon;
  final Color? iconColor;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 21, color: iconColor ?? c.muted),
            const SizedBox(width: 15),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: geist(16, 500, color: danger ? c.danger : c.ink),
                    ),
                    ?tag,
                  ],
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle!,
                      style: geist(14, 400, color: c.muted, height: 1.35),
                    ),
                  ),
              ],
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: 12),
            Flexible(
              flex: 0,
              child: Text(
                value!,
                textAlign: TextAlign.end,
                style: geist(16, 400, color: c.muted),
              ),
            ),
          ],
          if (trailing != null)
            Padding(padding: const EdgeInsets.only(left: 12), child: trailing)
          else if (onTap != null)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Icon(
                AppIcons.chevronRight,
                size: 18,
                color: c.muted.withValues(alpha: 0.7),
              ),
            ),
        ],
      ),
    );
    return onTap == null
        ? row
        : Pressable(onTap: onTap, scale: 0.985, child: row);
  }
}

class ToggleRow extends StatelessWidget {
  const ToggleRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon,
    this.subtitle,
    this.tag,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  /// Next to the title.
  final Widget? tag;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: ListRow(
        title: title,
        subtitle: subtitle,
        icon: icon,
        tag: tag,
        trailing: Switch(value: value, onChanged: onChanged),
      ),
    ),
  );
}

/// Rows of one card, separated by hairlines.
class RowsCard extends StatelessWidget {
  const RowsCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
    child: Column(
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) Divider(height: 1, color: context.colors.line),
          child,
        ],
      ],
    ),
  );
}

/// Segmented choice; every option takes the same width.
class Segments<T> extends StatelessWidget {
  const Segments({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
    this.locked,
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  /// Values shown with a lock: they need Plus.
  final bool Function(T)? locked;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final index = values.indexOf(selected);
    // Equal parts, unless one label is much longer than the others.
    final lengths = [for (final v in values) label(v).length];
    final longest = lengths.reduce(max);
    final flex = [
      for (final n in lengths)
        values.length > 4 && n == longest && n > 6 ? 15 : 10,
    ];
    final all = flex.fold(0, (a, b) => a + b);
    final before = flex.take(max(0, index)).fold(0, (a, b) => a + b);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.fill,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          if (index >= 0)
            Positioned.fill(
              child: AnimatedAlign(
                duration: context.reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment(
                  values.length == 1 ? 0 : before / (all - flex[index]) * 2 - 1,
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: flex[index] / all,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.isDark
                          ? const Color(0xFF35406F)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Row(
            children: [
              for (final (i, v) in values.indexed)
                Expanded(
                  flex: flex[i],
                  child: Pressable(
                    selected: v == selected,
                    onTap: () => onChanged(v),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 42),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          children: [
                            if (locked?.call(v) ?? false) ...[
                              Icon(AppIcons.lock, size: 13, color: c.muted),
                              const SizedBox(width: 5),
                            ],
                            Text(
                              label(v),
                              style: geist(
                                15,
                                600,
                                color: v == selected ? c.ink : c.muted,
                              ),
                            ),
                          ],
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
}

/// A number with its label, for rows of two to four.
class Stat extends StatelessWidget {
  const Stat({
    super.key,
    required this.value,
    required this.label,
    this.unit,
    this.size = 26,
    this.color,
  });

  final String value;
  final String label;
  final String? unit;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                text: value,
                style: geist(size, 600, color: color ?? c.ink, height: 1.15),
                children: [
                  if (unit != null)
                    TextSpan(
                      text: ' $unit',
                      style: geist(size * 0.56, 500, color: c.muted),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(label, style: geist(13, 400, color: c.muted, height: 1.3)),
        ],
      ),
    );
  }
}

/// A page opened on top of the tabs: back button, title, scrolling content.
class SubPage extends StatelessWidget {
  const SubPage({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.bottom,
    this.closeIcon = false,
  });

  final String title;
  final List<Widget> children;
  final List<Widget> actions;

  /// Stays in place below the scrolling content.
  final Widget? bottom;
  final bool closeIcon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.page,
      body: AuroraWash(
        child: SafeArea(
          bottom: bottom != null,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxPageWidth),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
                    child: Row(
                      children: [
                        CircleButton(
                          icon: closeIcon
                              ? AppIcons.close
                              : AppIcons.chevronLeft,
                          label: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                          color: Colors.transparent,
                          onTap: () => Navigator.maybePop(context),
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: geist(19, 600, color: c.ink),
                            ),
                          ),
                        ),
                        ...actions,
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        8,
                        16,
                        (bottom == null
                                ? MediaQuery.paddingOf(context).bottom
                                : 0) +
                            28,
                      ),
                      children: children,
                    ),
                  ),
                  if (bottom != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: bottom,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<T?> openPage<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

/// Bottom sheet with the app's padding; grows with its content and moves up
/// with the keyboard.
Future<T?> openSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: maxPageWidth),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: builder(context),
          ),
        ),
      ),
    );

/// Title and short text at the top of a sheet.
class SheetHeader extends StatelessWidget {
  const SheetHeader(this.title, {super.key, this.body});

  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: geist(22, 600, color: c.ink, height: 1.2),
          ),
        ),
        if (body != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              body!,
              textAlign: TextAlign.center,
              style: geist(15, 400, color: c.muted, height: 1.45),
            ),
          ),
      ],
    );
  }
}

/// Marks what belongs to the subscription.
class PlusTag extends StatelessWidget {
  const PlusTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: NightSky.line,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text('PLUS', style: geist(11, 700, color: Colors.white)),
    );
  }
}

/// Thin rounded progress line.
class ProgressLine extends StatelessWidget {
  const ProgressLine(
    this.value, {
    super.key,
    this.color,
    this.height = 8,
    this.track,
  });

  final double value;
  final Color? color;
  final Color? track;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: ColoredBox(
        color: track ?? c.fill,
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: value.clamp(0.0, 1.0)),
            duration: context.reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: v,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  gradient: color == null ? NightSky.line : null,
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
