import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_palette.dart';
import '../../../../shared/models/app_settings.dart';
import '../../../settings/presentation/providers/settings_provider.dart';

enum CalcButtonType { number, operator, function, utility, equals, memory }

class CalcButton extends ConsumerStatefulWidget {
  final String label;
  final VoidCallback onTap;
  final CalcButtonType type;
  final bool flexWide;
  final IconData? icon;
  final String? semanticsLabel;
  final bool emphasized;

  const CalcButton({
    super.key,
    required this.label,
    required this.onTap,
    this.type = CalcButtonType.number,
    this.flexWide = false,
    this.icon,
    this.semanticsLabel,
    this.emphasized = false,
  });

  @override
  ConsumerState<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends ConsumerState<CalcButton> with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late final AnimationController _popController;
  late final Animation<double> _pop;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      reverseDuration: const Duration(milliseconds: 140),
    );
    _pop = CurvedAnimation(parent: _popController, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
  }

  @override
  void dispose() {
    _popController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    if (!_pressed) setState(() => _pressed = true);
    _popController.stop();
    _popController.value = 0;
  }

  void _handleTapUp(TapUpDetails _) {
    if (_pressed) setState(() => _pressed = false);
    _triggerPop();
  }

  void _handleTapCancel() {
    if (_pressed) setState(() => _pressed = false);
  }

  void _triggerPop() {
    final settings = ref.read(settingsProvider);
    if (!settings.animationsEnabled || settings.reducedMotion) return;
    _popController.forward(from: 0).then((_) {
      if (mounted) _popController.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = _style(isDark, settings);
    final radius = settings.buttonRadius;
    final labelSize = (widget.type == CalcButtonType.function ? 16.0 : 22.0) * (settings.largeLabels ? 1.12 : 1.0);
    final animsOn = settings.animationsEnabled && !settings.reducedMotion;

    return Semantics(
      button: true,
      label: widget.semanticsLabel ?? widget.label,
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: () {
          if (settings.soundFeedback) {
            // lightweight system click (offline)
            // ignore: deprecated_member_use
            Feedback.forTap(context);
          }
          widget.onTap();
        },
        child: AnimatedBuilder(
          animation: _pop,
          builder: (context, child) {
            final popScale = animsOn ? (_pop.value * 0.05) : 0.0;
            final scale = _pressed ? 0.93 : (1.0 + popScale);
            return Transform.scale(
              scale: scale,
              child: child,
            );
          },
          child: AnimatedContainer(
            duration: Duration(milliseconds: animsOn ? 140 : 0),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: style.gradient,
              color: style.gradient == null ? style.background : null,
              border: Border.all(
                color: _pressed ? style.glow.withValues(alpha: 0.45) : style.border,
                width: 1,
              ),
              boxShadow: settings.highContrast
                  ? []
                  : [
                      BoxShadow(
                        color: style.glow.withValues(alpha: _pressed ? 0.28 : 0.12),
                        blurRadius: _pressed ? 10 : 14,
                        offset: Offset(0, _pressed ? 3 : 8),
                      ),
                    ],
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedOpacity(
                    duration: Duration(milliseconds: animsOn ? 120 : 0),
                    opacity: _pressed ? 1 : 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(radius),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withValues(alpha: isDark ? 0.10 : 0.18),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: widget.icon != null
                        ? Icon(widget.icon, color: style.foreground, size: 24)
                        : FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.label,
                              style: TextStyle(
                                color: style.foreground,
                                fontSize: labelSize,
                                fontWeight: widget.type == CalcButtonType.equals || widget.type == CalcButtonType.operator
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _CalcButtonStyle _style(bool isDark, AppSettingsData settings) {
    final baseBg = isDark
        ? Colors.white.withValues(alpha: settings.glassOpacity)
        : Colors.white.withValues(alpha: (settings.glassOpacity + 0.45).clamp(0.3, 0.85));
    final baseBorder = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.white.withValues(alpha: 0.85);
    final baseText = isDark ? Colors.white : const Color(0xFF1A2540);

    final outlined = settings.buttonStyle == ButtonStyleType.outlined;
    final solid = settings.buttonStyle == ButtonStyleType.solid;
    final minimal = settings.buttonStyle == ButtonStyleType.minimal;

    Color bg(Color c) {
      if (outlined || minimal) return Colors.transparent;
      if (solid) return c.withValues(alpha: isDark ? 0.95 : 1.0);
      return c;
    }

    switch (widget.type) {
      case CalcButtonType.number:
        return _CalcButtonStyle(
          background: bg(baseBg),
          border: outlined ? settings.accentColor.withValues(alpha: 0.25) : (minimal ? Colors.transparent : baseBorder),
          foreground: baseText,
          glow: Colors.black,
        );
      case CalcButtonType.operator:
        final c = isDark ? const Color(0xFF27345E).withValues(alpha: 0.85) : const Color(0xFFE6EBFF);
        return _CalcButtonStyle(
          background: bg(c),
          border: outlined ? settings.accentColor.withValues(alpha: 0.6) : (isDark ? AppPalette.electricBlue.withValues(alpha: 0.35) : const Color(0xFFB9C8FF)),
          foreground: isDark ? const Color(0xFF9DB8FF) : const Color(0xFF4465D6),
          glow: AppPalette.electricBlue,
        );
      case CalcButtonType.function:
        final c = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white.withValues(alpha: 0.60);
        return _CalcButtonStyle(
          background: bg(c),
          border: outlined ? (isDark ? Colors.white24 : Colors.black26) : (isDark ? Colors.white.withValues(alpha: 0.10) : Colors.white.withValues(alpha: 0.9)),
          foreground: isDark ? const Color(0xFFD7DEEF) : const Color(0xFF394867),
          glow: AppPalette.purple,
        );
      case CalcButtonType.utility:
        final c = isDark ? const Color(0xFF3A2840).withValues(alpha: 0.65) : const Color(0xFFF4E9F4);
        return _CalcButtonStyle(
          background: bg(c),
          border: outlined ? AppPalette.pinkGlow.withValues(alpha: 0.6) : (isDark ? const Color(0xFFFF8FCF).withValues(alpha: 0.22) : const Color(0xFFF0CFE2)),
          foreground: isDark ? const Color(0xFFFFA9D6) : const Color(0xFFB14D7A),
          glow: AppPalette.pinkGlow,
        );
      case CalcButtonType.memory:
        final c = isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white.withValues(alpha: 0.55);
        return _CalcButtonStyle(
          background: bg(c),
          border: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.8),
          foreground: isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary,
          glow: AppPalette.cyan,
        );
      case CalcButtonType.equals:
        return _CalcButtonStyle(
          background: null,
          gradient: settings.buttonStyle == ButtonStyleType.outlined || settings.buttonStyle == ButtonStyleType.minimal
              ? null
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [settings.accentColor, AppPalette.purple],
                ),
          border: Colors.white.withValues(alpha: 0.25),
          foreground: (settings.buttonStyle == ButtonStyleType.outlined || settings.buttonStyle == ButtonStyleType.minimal)
              ? settings.accentColor
              : Colors.white,
          glow: settings.accentColor,
        );
    }
  }
}

class _CalcButtonStyle {
  final Color? background;
  final Gradient? gradient;
  final Color border;
  final Color foreground;
  final Color glow;

  const _CalcButtonStyle({
    required this.background,
    this.gradient,
    required this.border,
    required this.foreground,
    required this.glow,
  });
}
