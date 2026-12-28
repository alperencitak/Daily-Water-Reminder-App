import 'dart:math';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../kit.dart';
import '../theme.dart';

class NavItem {
  const NavItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// The tabs, on a pill of frosted glass that floats above the page. The page
/// scrolls on behind it; lists leave room with [MediaQuery.paddingOf].
class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
  });

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onChanged;

  static const _height = 66.0;
  static const _inset = 6.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = context.isDark;
    final shape = BorderRadius.circular(_height / 2);
    return DecoratedBox(
      // What scrolls under the pill fades away towards the edge.
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.page.withValues(alpha: 0), c.page.withValues(alpha: 0.92)],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          14,
          16,
          max(MediaQuery.paddingOf(context).bottom, 8) + 6,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: shape,
                boxShadow: [
                  BoxShadow(
                    color: dark
                        ? const Color(0x99000000)
                        : const Color(0x332A3290),
                    blurRadius: 30,
                    spreadRadius: -6,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: shape,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    height: _height,
                    padding: const EdgeInsets.all(_inset),
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color(0xC2182042)
                          : const Color(0xCCFFFFFF),
                      borderRadius: shape,
                      border: Border.all(
                        color: dark
                            ? const Color(0x24FFFFFF)
                            : const Color(0xE6FFFFFF),
                      ),
                    ),
                    child: Stack(
                      children: [
                        AnimatedAlign(
                          duration: context.reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 340),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment(
                            index / (items.length - 1) * 2 - 1,
                            0,
                          ),
                          child: FractionallySizedBox(
                            widthFactor: 1 / items.length,
                            heightFactor: 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: NightSky.line,
                                borderRadius: BorderRadius.circular(
                                  _height / 2 - _inset,
                                ),
                                boxShadow: NightSky.glow,
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            for (final (i, item) in items.indexed)
                              Expanded(
                                child: _Tab(
                                  item,
                                  selected: i == index,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    onChanged(i);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab(this.item, {required this.selected, required this.onTap});

  final NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : context.colors.muted;
    return Pressable(
      selected: selected,
      label: item.label,
      scale: 0.94,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item.icon, size: 21, color: color),
          const SizedBox(height: 3),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item.label,
                maxLines: 1,
                // The pill has a fixed height; screen readers read the label.
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.15),
                style: geist(11.5, selected ? 600 : 500, color: color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
