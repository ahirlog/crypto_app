import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.shell, super.key});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: shell,
      bottomNavigationBar: AnimatedNavBar(
        currentIndex: shell.currentIndex,
        onTap: (i) {
          Haptics.selection();
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
        items: [
          NavItem(Icons.space_dashboard_outlined, Icons.space_dashboard_rounded, l10n.navHome),
          NavItem(Icons.candlestick_chart_outlined, Icons.candlestick_chart_rounded, l10n.navMarkets),
          NavItem(Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_rounded, l10n.navPortfolio),
          NavItem(Icons.notifications_none_rounded, Icons.notifications_rounded, l10n.navAlerts),
        ],
      ),
    );
  }
}

class NavItem {
  const NavItem(this.icon, this.activeIcon, this.label);
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// Bottom bar with a sliding pill indicator and bouncy active icon.
class AnimatedNavBar extends StatelessWidget {
  const AnimatedNavBar({required this.currentIndex, required this.onTap, required this.items, super.key});

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = Motion.duration(context, AppDurations.slow);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outline.withValues(alpha: 0.6))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth / items.length;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: duration,
                    curve: AppCurves.emphasized,
                    left: w * currentIndex + (w - 56) / 2,
                    top: 8,
                    width: 56,
                    height: 30,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: _NavButton(item: items[i], selected: i == currentIndex, onTap: () => onTap(i)),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});
  final NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.colors.primary : context.colors.onSurfaceVariant;
    final duration = Motion.duration(context, AppDurations.medium);
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.12 : 1,
              duration: duration,
              curve: AppCurves.overshoot,
              child: AnimatedSwitcher(
                duration: duration,
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: Icon(selected ? item.activeIcon : item.icon, key: ValueKey(selected), color: color, size: 22),
              ),
            ),
            const SizedBox(height: 6),
            AnimatedDefaultTextStyle(
              duration: duration,
              style: context.text.labelSmall!.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              child: Text(item.label, maxLines: 1),
            ),
          ],
        ),
      ),
    );
  }
}

/// Keeps every tab alive (like IndexedStack) while fading/zooming between
/// them — Material "fade through".
class FadeThroughBranches extends StatelessWidget {
  const FadeThroughBranches({required this.currentIndex, required this.children, super.key});

  final int currentIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final duration = Motion.duration(context, AppDurations.medium);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < children.length; i++)
          _Branch(active: i == currentIndex, duration: duration, child: children[i]),
      ],
    );
  }
}

class _Branch extends StatelessWidget {
  const _Branch({required this.active, required this.duration, required this.child});
  final bool active;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !active,
      child: ExcludeFocus(
        excluding: !active,
        child: ExcludeSemantics(
          excluding: !active,
          // The fade itself must keep ticking while the branch goes inactive;
          // only the branch content's own animations are paused.
          child: AnimatedOpacity(
            opacity: active ? 1 : 0,
            duration: duration,
            curve: active ? const Interval(0.35, 1, curve: Curves.easeOut) : Curves.easeIn,
            child: AnimatedScale(
              scale: active ? 1 : 0.97,
              duration: duration,
              curve: AppCurves.standard,
              child: TickerMode(enabled: active, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
