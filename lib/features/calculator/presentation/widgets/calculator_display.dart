import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_palette.dart';
import '../../../../shared/widgets/glass_container.dart';
import '../../../settings/presentation/providers/settings_provider.dart';

class CalculatorDisplay extends ConsumerStatefulWidget {
  final String expression;
  final String result;
  final String? error;
  final String angleModeLabel;
  final bool hasMemory;

  const CalculatorDisplay({
    super.key,
    required this.expression,
    required this.result,
    this.error,
    required this.angleModeLabel,
    required this.hasMemory,
  });

  @override
  ConsumerState<CalculatorDisplay> createState() => _CalculatorDisplayState();
}

class _CalculatorDisplayState extends ConsumerState<CalculatorDisplay> {
  final ScrollController _exprController = ScrollController();

  @override
  void didUpdateWidget(covariant CalculatorDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expression != widget.expression) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_exprController.hasClients) {
          _exprController.jumpTo(_exprController.position.maxScrollExtent);
        }
      });
    }
  }

  @override
  void dispose() {
    _exprController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayFont = settings.displayFontFamily;
    final secondary = isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary;
    final primary = isDark ? AppPalette.darkTextPrimary : AppPalette.lightTextPrimary;
    final errorColor = AppPalette.error;

    return GlassContainer(
      borderRadius: 28,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      blur: 20,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 95;
          final showBadges = constraints.maxHeight >= 68;
          final exprSize = compact ? 18.0 : 22.0;
          final resultSize = compact
              ? (widget.error != null ? 20.0 : 32.0)
              : (widget.error != null ? 24.0 : 46.0);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (showBadges)
                Row(
                  children: [
                    _Badge(label: widget.angleModeLabel, active: true),
                    const SizedBox(width: 8),
                    if (widget.hasMemory) const _Badge(label: 'M', active: false),
                    const Spacer(),
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: compact ? 12 : 14,
                      color: isDark
                          ? AppPalette.cyan.withValues(alpha: 0.75)
                          : AppPalette.lightPrimary.withValues(alpha: 0.65),
                    ),
                  ],
                ),
              if (showBadges) SizedBox(height: compact ? 2 : 6),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomRight,
                    child: SizedBox(
                      width: constraints.maxWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          SingleChildScrollView(
                            controller: _exprController,
                            scrollDirection: Axis.horizontal,
                            reverse: false,
                            child: Text(
                              widget.expression.isEmpty ? '0' : widget.expression,
                              style: GoogleFonts.getFont(displayFont,
                                color: widget.expression.isEmpty
                                    ? secondary.withValues(alpha: 0.65)
                                    : (isDark ? Colors.white.withValues(alpha: 0.96) : const Color(0xFF1E2942)),
                                fontSize: exprSize,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.4,
                                height: 1.2,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                              maxLines: 1,
                            ),
                          ),
                          SizedBox(height: compact ? 2 : 6),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, anim) {
                              return FadeTransition(
                                opacity: anim,
                                child: SlideTransition(
                                  position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(anim),
                                  child: child,
                                ),
                              );
                            },
                            child: Align(
                              key: ValueKey<String>('${widget.result}_${widget.error ?? ''}'),
                              alignment: Alignment.centerRight,
                              child: Text(
                                widget.error ?? widget.result,
                                maxLines: 1,
                                style: GoogleFonts.getFont(displayFont,
                                  color: widget.error != null ? errorColor : primary,
                                  fontSize: resultSize,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.5,
                                  height: 1.1,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final bool active;
  const _Badge({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: active
            ? (isDark ? AppPalette.electricBlue.withValues(alpha: 0.16) : AppPalette.lightPrimary.withValues(alpha: 0.10))
            : (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.7)),
        border: Border.all(
          color: active
              ? (isDark ? AppPalette.electricBlue.withValues(alpha: 0.35) : AppPalette.lightPrimary.withValues(alpha: 0.25))
              : (isDark ? Colors.white.withValues(alpha: 0.10) : Colors.white.withValues(alpha: 0.9)),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: active
              ? (isDark ? const Color(0xFF9DB8FF) : AppPalette.lightPrimary)
              : (isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary),
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
