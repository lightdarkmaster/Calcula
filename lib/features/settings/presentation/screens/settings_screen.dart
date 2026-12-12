import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_palette.dart';
import '../../../../shared/models/app_settings.dart';
import '../../../../shared/widgets/ambient_background.dart';
import '../../../../shared/widgets/glass_container.dart';
import '../../../history/presentation/providers/history_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _fontOptions = [
    'Inter', 'Outfit', 'Roboto', 'Poppins', 'Nunito Sans',
    'Montserrat', 'Lato', 'Open Sans', 'Space Grotesk', 'DM Sans', 'Plus Jakarta Sans'
  ];

  static const _themePresets = <Map<String, String>>[
    {'id': 'midnight_glass', 'name': 'Midnight Glass', 'gradient': 'midnight'},
    {'id': 'aurora', 'name': 'Aurora', 'gradient': 'aurora'},
    {'id': 'sunset_glow', 'name': 'Sunset Glow', 'gradient': 'sunset'},
    {'id': 'ocean_breeze', 'name': 'Ocean Breeze', 'gradient': 'aurora'},
    {'id': 'minimal_light', 'name': 'Minimal Light', 'gradient': 'midnight'},
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: AmbientBackground(
        gradientKey: settings.backgroundGradient,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    _BackButton(onTap: () => Navigator.pop(context)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('Settings', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 30)),
                    ),
                    TextButton(onPressed: notifier.resetAll, child: const Text('Reset all')),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    children: [
                      _Section(
                        title: 'Appearance & Themes',
                        child: Column(
                          children: [
                            _Tile(
                              icon: Icons.brightness_6_rounded,
                              title: 'Theme mode',
                              subtitle: _themeLabel(settings.themeMode),
                              trailing: DropdownButton<ThemeMode>(
                                value: settings.themeMode,
                                underline: const SizedBox.shrink(),
                                dropdownColor: isDark ? const Color(0xFF1A223A) : Colors.white,
                                onChanged: (v) { if (v != null) notifier.setThemeMode(v); },
                                items: const [
                                  DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                                  DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                                  DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                                ],
                              ),
                            ),
                            const _Divider(),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text('Theme presets', style: TextStyle(color: isDark ? Colors.white : const Color(0xFF17213A), fontWeight: FontWeight.w600)),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                              child: Wrap(
                                spacing: 8, runSpacing: 8,
                                children: [
                                  for (final p in _themePresets)
                                    _ChoiceChip(
                                      label: p['name']!,
                                      selected: settings.activeThemePreset == p['id'],
                                      onTap: () {
                                        notifier.setActiveThemePreset(p['id']!);
                                        notifier.setBackgroundGradient(p['gradient']!);
                                        if (p['id'] == 'minimal_light') notifier.setThemeMode(ThemeMode.light);
                                        if (p['id'] == 'midnight_glass' || p['id'] == 'aurora' || p['id'] == 'sunset_glow' || p['id'] == 'ocean_breeze') {
                                          notifier.setThemeMode(ThemeMode.dark);
                                        }
                                      },
                                    ),
                                ],
                              ),
                            ),
                            const _Divider(),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                              child: Row(children: [
                                Icon(Icons.color_lens_rounded, size: 20, color: isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary),
                                const SizedBox(width: 12),
                                Text('Accent color', style: TextStyle(color: isDark ? Colors.white : const Color(0xFF17213A), fontWeight: FontWeight.w600)),
                              ]),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                              child: Wrap(spacing: 10, runSpacing: 10, children: [
                                for (final color in _accentOptions)
                                  _ColorDot(color: color, selected: settings.accentColor.toARGB32() == color.toARGB32(), onTap: () => notifier.setAccentColor(color)),
                              ]),
                            ),
                            const _Divider(),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                              child: Row(children: [
                                Icon(Icons.gradient_rounded, size: 20, color: isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary),
                                const SizedBox(width: 12),
                                Text('Background gradient', style: TextStyle(color: isDark ? Colors.white : const Color(0xFF17213A), fontWeight: FontWeight.w600)),
                              ]),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                              child: Wrap(spacing: 8, runSpacing: 8, children: [
                                _ChoiceChip(label: 'Midnight', selected: settings.backgroundGradient == 'midnight', onTap: () => notifier.setBackgroundGradient('midnight')),
                                _ChoiceChip(label: 'Aurora', selected: settings.backgroundGradient == 'aurora', onTap: () => notifier.setBackgroundGradient('aurora')),
                                _ChoiceChip(label: 'Sunset', selected: settings.backgroundGradient == 'sunset', onTap: () => notifier.setBackgroundGradient('sunset')),
                                _ChoiceChip(label: 'Ocean', selected: settings.backgroundGradient == 'ocean', onTap: () => notifier.setBackgroundGradient('ocean')),
                                _ChoiceChip(label: 'Forest', selected: settings.backgroundGradient == 'forest', onTap: () => notifier.setBackgroundGradient('forest')),
                                _ChoiceChip(label: 'Rose', selected: settings.backgroundGradient == 'rose', onTap: () => notifier.setBackgroundGradient('rose')),
                              ]),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      _Section(title: 'Typography', child: Column(children: [
                        _Tile(
                          icon: Icons.font_download_rounded,
                          title: 'App font',
                          subtitle: settings.fontFamily,
                          trailing: DropdownButton<String>(
                            value: _fontOptions.contains(settings.fontFamily) ? settings.fontFamily : 'Inter',
                            underline: const SizedBox.shrink(),
                            dropdownColor: isDark ? const Color(0xFF1A223A) : Colors.white,
                            onChanged: (v) { if (v != null) notifier.setFontFamily(v); },
                            items: [for (final f in _fontOptions) DropdownMenuItem(value: f, child: Text(f, overflow: TextOverflow.ellipsis))],
                          ),
                        ),
                        const _Divider(),
                        _Tile(
                          icon: Icons.calculate_outlined,
                          title: 'Display font',
                          subtitle: settings.displayFontFamily,
                          trailing: DropdownButton<String>(
                            value: _fontOptions.contains(settings.displayFontFamily) ? settings.displayFontFamily : 'Inter',
                            underline: const SizedBox.shrink(),
                            dropdownColor: isDark ? const Color(0xFF1A223A) : Colors.white,
                            onChanged: (v) { if (v != null) notifier.setDisplayFontFamily(v); },
                            items: [for (final f in _fontOptions) DropdownMenuItem(value: f, child: Text(f, overflow: TextOverflow.ellipsis))],
                          ),
                        ),
                        const _Divider(),
                        _SliderTile(
                          icon: Icons.format_size_rounded,
                          title: 'Font scale',
                          valueLabel: settings.fontScale.toStringAsFixed(2),
                          value: settings.fontScale, min: 0.85, max: 1.3, divisions: 9,
                          onChanged: notifier.setFontScale,
                        ),
                        const _Divider(),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: GlassContainer(
                            borderRadius: 18,
                            padding: const EdgeInsets.all(14),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text('125 × 875 + 250', style: TextStyle(color: isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary)),
                              const SizedBox(height: 6),
                              Text('109,625', style: Theme.of(context).textTheme.headlineMedium),
                            ]),
                          ),
                        ),
                        Align(alignment: Alignment.centerRight, child: Padding(padding: const EdgeInsets.only(right: 8, bottom: 8), child: TextButton(onPressed: notifier.resetTypography, child: const Text('Reset typography')))),
                      ])),
                      const SizedBox(height: 14),
                      _Section(title: 'Keypad & Buttons', child: Column(children: [
                        _Tile(
                          icon: Icons.style_rounded,
                          title: 'Button style',
                          subtitle: settings.buttonStyle.name,
                          trailing: DropdownButton<ButtonStyleType>(
                            value: settings.buttonStyle,
                            underline: const SizedBox.shrink(),
                            dropdownColor: isDark ? const Color(0xFF1A223A) : Colors.white,
                            onChanged: (v) { if (v != null) notifier.setButtonStyle(v); },
                            items: [for (final s in ButtonStyleType.values) DropdownMenuItem(value: s, child: Text(s.name))],
                          ),
                        ),
                        const _Divider(),
                        _SliderTile(icon: Icons.rounded_corner_rounded, title: 'Button radius', valueLabel: settings.buttonRadius.toStringAsFixed(0), value: settings.buttonRadius, min: 8, max: 32, divisions: 24, onChanged: notifier.setButtonRadius),
                        const _Divider(),
                        _SliderTile(icon: Icons.grid_view_rounded, title: 'Button spacing', valueLabel: settings.buttonSpacing.toStringAsFixed(0), value: settings.buttonSpacing, min: 4, max: 16, divisions: 12, onChanged: notifier.setButtonSpacing),
                        const _Divider(),
                        _SliderTile(icon: Icons.blur_on_rounded, title: 'Glass blur', valueLabel: settings.glassBlur.toStringAsFixed(0), value: settings.glassBlur, min: 0, max: 30, divisions: 30, onChanged: notifier.setGlassBlur),
                      ])),
                      const SizedBox(height: 14),
                      _Section(title: 'Calculator Preferences', child: Column(children: [
                        _Tile(icon: Icons.calculate_rounded, title: 'Default mode', subtitle: settings.defaultMode == CalculatorMode.scientific ? 'Scientific' : 'Standard', trailing: DropdownButton<CalculatorMode>(value: settings.defaultMode, underline: const SizedBox.shrink(), dropdownColor: isDark ? const Color(0xFF1A223A) : Colors.white, onChanged: (v){ if(v!=null) notifier.setDefaultMode(v); }, items: const [DropdownMenuItem(value: CalculatorMode.standard, child: Text('Standard')), DropdownMenuItem(value: CalculatorMode.scientific, child: Text('Scientific'))])),
                        const _Divider(),
                        _Tile(icon: Icons.straighten_rounded, title: 'Angle mode', subtitle: settings.angleMode == AngleMode.deg ? 'Degrees (DEG)' : 'Radians (RAD)', trailing: DropdownButton<AngleMode>(value: settings.angleMode, underline: const SizedBox.shrink(), dropdownColor: isDark ? const Color(0xFF1A223A) : Colors.white, onChanged: (v){ if(v!=null) notifier.setAngleMode(v); }, items: const [DropdownMenuItem(value: AngleMode.deg, child: Text('DEG')), DropdownMenuItem(value: AngleMode.rad, child: Text('RAD'))])),
                        const _Divider(),
                        _SliderTile(icon: Icons.pin_rounded, title: 'Decimal precision', valueLabel: '${settings.decimalPrecision} digits', value: settings.decimalPrecision.toDouble(), min: 2, max: 16, divisions: 14, onChanged: (v) => notifier.setDecimalPrecision(v.round())),
                        const _Divider(),
                        _SwitchTile(icon: Icons.format_list_numbered_rounded, title: 'Thousands separator', subtitle: 'Format large numbers for readability', value: settings.useThousandsSeparator, onChanged: (_) => notifier.toggleThousandsSeparator()),
                        const _Divider(),
                        _SwitchTile(icon: Icons.science_outlined, title: 'Scientific notation', subtitle: 'Show very large/small results in scientific notation', value: settings.scientificNotation, onChanged: (_) => notifier.toggleScientificNotation()),
                        const _Divider(),
                        _SwitchTile(icon: Icons.save_rounded, title: 'Auto-save history', subtitle: 'Save successful calculations automatically', value: settings.autoSaveHistory, onChanged: (_) => notifier.toggleAutoSaveHistory()),
                      ])),
                      const SizedBox(height: 14),
                      _Section(title: 'Interaction & Accessibility', child: Column(children: [
                        _SwitchTile(icon: Icons.vibration_rounded, title: 'Haptic feedback', subtitle: 'Subtle vibration on button presses', value: settings.hapticFeedback, onChanged: (_) => notifier.toggleHaptic()),
                        const _Divider(),
                        _Tile(icon: Icons.tune_rounded, title: 'Haptic strength', subtitle: settings.hapticStrength.name, trailing: DropdownButton<HapticStrength>(value: settings.hapticStrength, underline: const SizedBox.shrink(), dropdownColor: isDark ? const Color(0xFF1A223A) : Colors.white, onChanged: (v){ if(v!=null) notifier.setHapticStrength(v); }, items: [for (final h in HapticStrength.values) DropdownMenuItem(value: h, child: Text(h.name))])),
                        const _Divider(),
                        _SwitchTile(icon: Icons.volume_up_rounded, title: 'Button sound effects', subtitle: 'System click feedback when supported', value: settings.soundFeedback, onChanged: (_) => notifier.toggleSound()),
                        const _Divider(),
                        _SwitchTile(icon: Icons.animation_rounded, title: 'Animations', subtitle: 'Enable smooth transitions and effects', value: settings.animationsEnabled, onChanged: (_) => notifier.toggleAnimations()),
                        const _Divider(),
                        _SwitchTile(icon: Icons.motion_photos_off_rounded, title: 'Reduce motion', subtitle: 'Minimize nonessential motion', value: settings.reducedMotion, onChanged: (_) => notifier.toggleReducedMotion()),
                        const _Divider(),
                        _SwitchTile(icon: Icons.contrast_rounded, title: 'High contrast', subtitle: 'Increase text and control contrast', value: settings.highContrast, onChanged: (_) => notifier.toggleHighContrast()),
                        const _Divider(),
                        _SwitchTile(icon: Icons.text_fields_rounded, title: 'Larger labels', subtitle: 'Increase calculator button label size', value: settings.largeLabels, onChanged: (_) => notifier.toggleLargeLabels()),
                      ])),
                      const SizedBox(height: 14),
                      _Section(title: 'History', child: Column(children: [
                        _SwitchTile(icon: Icons.schedule_rounded, title: 'Show timestamps', subtitle: 'Show time on history cards', value: settings.showHistoryTimestamps, onChanged: (_) => notifier.toggleHistoryTimestamps()),
                        const _Divider(),
                        _SwitchTile(icon: Icons.view_agenda_rounded, title: 'Compact history', subtitle: 'Use denser history cards', value: settings.compactHistory, onChanged: (_) => notifier.toggleCompactHistory()),
                        const _Divider(),
                        _Tile(icon: Icons.delete_outline_rounded, title: 'Clear history', subtitle: 'Delete all saved calculations', trailing: FilledButton.tonal(onPressed: () => _clearHistory(context, ref), child: const Text('Clear'))),
                      ])),
                      const SizedBox(height: 14),
                      _Section(title: 'Backup & Reset', child: Column(children: [
                        _Tile(icon: Icons.palette_outlined, title: 'Reset appearance', subtitle: 'Restore default theme and visual settings', trailing: TextButton(onPressed: notifier.resetAppearance, child: const Text('Reset'))),
                        const _Divider(),
                        _Tile(icon: Icons.text_fields_rounded, title: 'Reset typography', subtitle: 'Restore default fonts and scale', trailing: TextButton(onPressed: notifier.resetTypography, child: const Text('Reset'))),
                        const _Divider(),
                        _Tile(icon: Icons.restart_alt_rounded, title: 'Reset all settings', subtitle: 'Restore all preferences to defaults (history not deleted)', trailing: TextButton(onPressed: notifier.resetAll, child: const Text('Reset'))),
                      ])),
                      const SizedBox(height: 14),
                      _Section(title: 'About', child: Column(children: [
                        _Tile(icon: Icons.info_outline_rounded, title: 'App version', subtitle: '1.0.0+1'),
                        const _Divider(),
                        _Tile(icon: Icons.privacy_tip_outlined, title: 'Privacy', subtitle: 'All data stays on your device. No internet required.'),
                        const _Divider(),
                        _Tile(
                          icon: Icons.person_outline_rounded,
                          title: 'About the developer',
                          subtitle: 'Christian Barbosa (lightdarkmaster)',
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _showDeveloperDialog(context),
                        ),
                        const _Divider(),
                        _Tile(icon: Icons.article_outlined, title: 'Open source licenses', subtitle: 'View third-party licenses', trailing: const Icon(Icons.chevron_right_rounded), onTap: () { showLicensePage(context: context, applicationName: 'Calcula', applicationVersion: '1.0.0'); }),
                      ])),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark: return 'Dark mode';
      case ThemeMode.light: return 'Light mode';
      case ThemeMode.system: return 'Follow system';
    }
  }

  static const List<Color> _accentOptions = [
    Color(0xFF638CFF), Color(0xFF5578E8), Color(0xFFA477FF), Color(0xFF55D6FF),
    Color(0xFFFF7AD9), Color(0xFF5BE4A8), Color(0xFFFFB86B), Color(0xFF4DD0A5),
    Color(0xFFFF6B6B), Color(0xFF7C5CFF), Color(0xFF00C2A8), Color(0xFF3DDC97),
    Color(0xFFFF9F43), Color(0xFF4DA3FF),
  ];

  void _showDeveloperDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog<void>(
      context: context,
      builder: (context) {
        Widget social(String label, String value, IconData icon) {
          final fg = isDark ? Colors.white : const Color(0xFF17213A);
          final sub = isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary;
          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: value));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label copied')));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white.withValues(alpha: 0.55),
                border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.75)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: LinearGradient(colors: [AppPalette.electricBlue.withValues(alpha: 0.85), AppPalette.purple.withValues(alpha: 0.85)]),
                    ),
                    child: Icon(icon, size: 18, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: fg, fontSize: 13)),
                        const SizedBox(height: 2),
                        Text(value, style: TextStyle(fontSize: 11, color: sub), overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.copy_rounded, size: 16, color: sub),
                ],
              ),
            ),
          );
        }

        final panelColor = isDark ? const Color(0xFF141B30) : Colors.white.withValues(alpha: 0.92);
        final border = isDark ? Colors.white.withValues(alpha: 0.10) : Colors.white.withValues(alpha: 0.8);
        final titleColor = isDark ? Colors.white : const Color(0xFF17213A);
        final sub = isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary;

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: panelColor,
              border: Border.all(color: border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.12),
                  blurRadius: 30,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [AppPalette.electricBlue, AppPalette.purple],
                            ),
                            boxShadow: [
                              BoxShadow(color: AppPalette.electricBlue.withValues(alpha: 0.28), blurRadius: 18, offset: const Offset(0, 8)),
                            ],
                          ),
                          child: const Icon(Icons.person_rounded, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Developer Page', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sub, letterSpacing: 0.3)),
                              const SizedBox(height: 4),
                              Text('Christian Barbosa', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: titleColor, height: 1.1)),
                              const SizedBox(height: 4),
                              Text('lightdarkmaster', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppPalette.electricBlue)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF4F7FF),
                        border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.07) : const Color(0xFFDDE6F8)),
                      ),
                      child: Text(
                        'Christian Barbosa is the developer behind Calcula, focused on building clean, useful, and polished mobile experiences. '
                        'He enjoys crafting practical apps with thoughtful design, smooth interactions, and reliable functionality.',
                        style: TextStyle(fontSize: 13, height: 1.5, color: sub),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Socials', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: titleColor)),
                    const SizedBox(height: 10),
                    social('GitHub', 'https://github.com/lightdarkmaster', Icons.code_rounded),
                    const SizedBox(height: 8),
                    social('Facebook', 'https://facebook.com/lightdarkmaster', Icons.facebook_rounded),
                    const SizedBox(height: 8),
                    social('X (Twitter)', 'https://x.com/lightdarkmaster', Icons.alternate_email_rounded),
                    const SizedBox(height: 10),
                    Text('Tap a social to copy the link.', style: TextStyle(fontSize: 11, color: sub)),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _clearHistory(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('This will permanently delete all saved calculations.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), style: FilledButton.styleFrom(backgroundColor: AppPalette.error), child: const Text('Clear')),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(historyProvider.notifier).clearAll();
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('History cleared')));
    }
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(6, 0, 6, 10), child: Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary))),
      GlassContainer(borderRadius: 22, padding: EdgeInsets.zero, child: child),
    ]);
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  const _Tile({required this.icon, required this.title, required this.subtitle, this.trailing, this.onTap});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(children: [
        Icon(icon, size: 20, color: isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(color: isDark ? Colors.white : const Color(0xFF17213A), fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(color: isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary, fontSize: 12)),
        ])),
        ?trailing,
      ]),
    ));
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon; final String title; final String subtitle; final bool value; final ValueChanged<bool> onChanged;
  const _SwitchTile({required this.icon, required this.title, required this.subtitle, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), child: Row(children: [
      Icon(icon, size: 20, color: isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(color: isDark ? Colors.white : const Color(0xFF17213A), fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(subtitle, style: TextStyle(color: isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary, fontSize: 12)),
      ])),
      Switch(value: value, onChanged: onChanged),
    ]));
  }
}

class _SliderTile extends StatelessWidget {
  final IconData icon; final String title; final String valueLabel; final double value; final double min; final double max; final int divisions; final ValueChanged<double> onChanged;
  const _SliderTile({required this.icon, required this.title, required this.valueLabel, required this.value, required this.min, required this.max, required this.divisions, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(14, 12, 14, 0), child: Row(children: [
        Icon(icon, size: 20, color: isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary),
        const SizedBox(width: 12),
        Expanded(child: Text(title, style: TextStyle(color: isDark ? Colors.white : const Color(0xFF17213A), fontWeight: FontWeight.w600))),
        Text(valueLabel, style: TextStyle(color: isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary)),
      ])),
      Slider(value: value.clamp(min, max), min: min, max: max, divisions: divisions, label: valueLabel, onChanged: onChanged),
    ]);
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Divider(height: 1, indent: 46, endIndent: 14, color: isDark ? Colors.white.withValues(alpha: 0.07) : Colors.black.withValues(alpha: 0.06));
  }
}

class _BackButton extends StatelessWidget {
  final VoidCallback onTap;
  const _BackButton({required this.onTap});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14), child: Container(width: 44, height: 44, decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.7), border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.10) : Colors.white.withValues(alpha: 0.8))), child: Icon(Icons.arrow_back_rounded, color: isDark ? Colors.white : AppPalette.lightTextPrimary)));
  }
}

class _ColorDot extends StatelessWidget {
  final Color color; final bool selected; final VoidCallback onTap;
  const _ColorDot({required this.color, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: AnimatedContainer(duration: const Duration(milliseconds: 180), width: 34, height: 34, padding: const EdgeInsets.all(3), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: selected ? color : Colors.transparent, width: 2)), child: Container(decoration: BoxDecoration(shape: BoxShape.circle, color: color), child: selected ? const Icon(Icons.check, size: 16, color: Colors.white) : null)));
  }
}

class _ChoiceChip extends StatelessWidget {
  final String label; final bool selected; final VoidCallback onTap;
  const _ChoiceChip({required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(onTap: onTap, child: AnimatedContainer(duration: const Duration(milliseconds: 180), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: selected ? AppPalette.accentGradient : null, color: selected ? null : (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.7)), border: Border.all(color: selected ? Colors.transparent : (isDark ? Colors.white.withValues(alpha: 0.10) : Colors.white.withValues(alpha: 0.8)))), child: Text(label, style: TextStyle(color: selected ? Colors.white : (isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary), fontWeight: FontWeight.w600))));
  }
}
