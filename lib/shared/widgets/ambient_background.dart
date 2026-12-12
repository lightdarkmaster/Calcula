import 'package:flutter/material.dart';

import '../../app/theme/color_palette.dart';

class AmbientBackground extends StatelessWidget {
  final Widget child;
  final String gradientKey;

  const AmbientBackground({
    super.key,
    required this.child,
    this.gradientKey = 'midnight',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = _resolveGradient(isDark);

    return DecoratedBox(
      decoration: BoxDecoration(gradient: gradient),
      child: Stack(
        children: [
          if (isDark) ...[
            Positioned(
              top: -80,
              left: -40,
              child: _GlowBlob(
                color: AppPalette.electricBlue.withValues(alpha: 0.22),
                size: 260,
              ),
            ),
            Positioned(
              top: 220,
              right: -60,
              child: _GlowBlob(
                color: AppPalette.purple.withValues(alpha: 0.18),
                size: 240,
              ),
            ),
            Positioned(
              bottom: 120,
              left: 20,
              child: _GlowBlob(
                color: AppPalette.cyan.withValues(alpha: 0.10),
                size: 200,
              ),
            ),
          ] else ...[
            Positioned(
              top: -60,
              left: -30,
              child: _GlowBlob(
                color: AppPalette.lightPrimary.withValues(alpha: 0.18),
                size: 260,
              ),
            ),
            Positioned(
              top: 260,
              right: -40,
              child: _GlowBlob(
                color: AppPalette.lightSecondary.withValues(alpha: 0.16),
                size: 220,
              ),
            ),
            Positioned(
              bottom: 80,
              left: 40,
              child: _GlowBlob(
                color: const Color(0xFF8ED7FF).withValues(alpha: 0.20),
                size: 200,
              ),
            ),
          ],
          child,
        ],
      ),
    );
  }

  LinearGradient _resolveGradient(bool isDark) {
    if (isDark) {
      switch (gradientKey) {
        case 'aurora':
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF07141F), Color(0xFF10243A), Color(0xFF0A1220)],
          );
        case 'sunset':
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A1020), Color(0xFF24142A), Color(0xFF120D1E)],
          );
        case 'ocean':
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF031B2E), Color(0xFF062A3F), Color(0xFF081826)],
          );
        case 'forest':
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF071A14), Color(0xFF102A1E), Color(0xFF091510)],
          );
        case 'rose':
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E0F1A), Color(0xFF2C1425), Color(0xFF140C16)],
          );
        case 'midnight':
        default:
          return AppPalette.darkAmbientGradient;
      }
    } else {
      switch (gradientKey) {
        case 'aurora':
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF0FAFF), Color(0xFFE8F4FF), Color(0xFFF3F8FF)],
          );
        case 'sunset':
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF5F7), Color(0xFFF8F0FF), Color(0xFFFFF8F1)],
          );
        case 'ocean':
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF0FAFF), Color(0xFFE6F6FF), Color(0xFFF2FBFF)],
          );
        case 'forest':
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF2FBF7), Color(0xFFEAF7F0), Color(0xFFF6FCF9)],
          );
        case 'rose':
          return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF5FA), Color(0xFFFDF0F6), Color(0xFFFFF8FB)],
          );
        case 'midnight':
        default:
          return AppPalette.lightAmbientGradient;
      }
    }
  }
}

class _GlowBlob extends StatelessWidget {
  final Color color;
  final double size;
  const _GlowBlob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
}
