import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';
import 'package:tesseract_ocr/ocr_engine_config.dart';

import '../../../../app/theme/color_palette.dart';
import '../../../../shared/models/app_settings.dart';
import '../../../../shared/models/calculation_entry.dart';
import '../../../../shared/widgets/ambient_background.dart';
import '../../../../shared/widgets/glass_container.dart';
import '../../../history/presentation/providers/history_provider.dart';
import '../../../history/presentation/screens/history_screen.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../providers/calculator_provider.dart';
import '../widgets/calculator_display.dart';
import '../widgets/calculator_keypad.dart';

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  final FocusNode _focusNode = FocusNode();
  bool? _lastScientific;
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _voiceAvailable = false;
  bool _isListening = false;

  String _normalizeSpokenMath(String input) {
    var s = input.toLowerCase().trim();
    final replacements = <MapEntry<RegExp, String>>[
      MapEntry(RegExp(r'(plus|add|added to)'), '+'),
      MapEntry(RegExp(r'(minus|subtract|less)'), '-'),
      MapEntry(RegExp(r'(times|multiply|multiplied by|into|x)'), '×'),
      MapEntry(RegExp(r'(divide|divided by|over)'), '÷'),
      MapEntry(RegExp(r'(point|dot)'), '.'),
      MapEntry(RegExp(r'(percent|percentage)'), '%'),
      MapEntry(RegExp(r'(open parenthesis|open bracket)'), '('),
      MapEntry(RegExp(r'(close parenthesis|close bracket)'), ')'),
      MapEntry(RegExp(r'(power|to the power of|raised to)'), '^'),
      MapEntry(RegExp(r'(pi)'), 'π'),
      MapEntry(RegExp(r'squared'), '^2'),
      MapEntry(RegExp(r'cubed'), '^3'),
    ];
    for (final r in replacements) {
      s = s.replaceAll(r.key, r.value);
    }
    // remove filler words
    s = s.replaceAll(RegExp(r'(calculate|what is|equals|equal|answer|please)'), ' ');
    // keep digits, operators, decimal, parens, pi, caret, spaces
    final cleaned = StringBuffer();
    for (final ch in s.split('')) {
      if (RegExp(r'[0-9+\-×÷*/().%^π ]').hasMatch(ch)) {
        cleaned.write(ch);
      }
    }
    return cleaned.toString().replaceAll('*', '×').replaceAll('/', '÷').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  Future<void> _scanProblem() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final panel = isDark ? const Color(0xFF141B30) : Colors.white.withValues(alpha: 0.96);
        final border = isDark ? Colors.white.withValues(alpha: 0.10) : Colors.white.withValues(alpha: 0.8);
        final textColor = isDark ? Colors.white : const Color(0xFF17213A);
        final sub = isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary;
        Widget option(IconData icon, String label, ImageSource value) {
          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.pop(sheetContext, value),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF4F7FF),
                border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFDDE6F8)),
              ),
              child: Row(children: [
                Icon(icon, color: textColor),
                const SizedBox(width: 12),
                Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
              ]),
            ),
          );
        }
        return Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(24), border: Border.all(color: border)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 42, height: 4, decoration: BoxDecoration(color: sub.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(99))),
            const SizedBox(height: 14),
            Text('Scan math problem', style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Take a photo or pick an image to extract and solve a calculation.', style: TextStyle(color: sub, fontSize: 13), textAlign: TextAlign.center),
            const SizedBox(height: 14),
            option(Icons.photo_camera_rounded, 'Camera', ImageSource.camera),
            const SizedBox(height: 10),
            option(Icons.photo_library_rounded, 'Gallery', ImageSource.gallery),
          ]),
        );
      },
    );
    if (source == null || !mounted) return;

    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source, imageQuality: 85);
      if (picked == null || !mounted) return;

      String raw = '';
      // Prefer Tesseract (offline) as requested; fall back to ML Kit if unavailable.
      try {
        raw = (await TesseractOcr.extractText(
          picked.path,
          config: const OCRConfig(language: 'eng', engine: OCREngine.tesseract),
        )).trim();
      } catch (_) {
        final inputImage = InputImage.fromFilePath(picked.path);
        final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
        final recognized = await recognizer.processImage(inputImage);
        await recognizer.close();
        raw = recognized.text.trim();
      }
      if (!mounted) return;
      if (raw.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No text detected in the image.')));
        return;
      }

      final expr = _extractMathExpression(raw);
      if (expr.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Detected text, but no math expression found: $raw')));
        return;
      }

      final notifier = ref.read(calculatorProvider.notifier);
      notifier.insertText(expr);
      // Try to evaluate immediately for convenience.
      notifier.evaluate();

      if (!mounted) return;
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final panel = isDark ? const Color(0xFF141B30) : Colors.white.withValues(alpha: 0.96);
      final border = isDark ? Colors.white.withValues(alpha: 0.10) : Colors.white.withValues(alpha: 0.8);
      final textColor = isDark ? Colors.white : const Color(0xFF17213A);
      final sub = isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary;
      await showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(22), border: Border.all(color: border)),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Scanned problem', style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Text('Detected', style: TextStyle(color: sub, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(raw, style: TextStyle(color: textColor, fontSize: 13)),
              const SizedBox(height: 10),
              Text('Expression', style: TextStyle(color: sub, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(expr, style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))),
            ]),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Scan failed: $e')));
    }
  }

  String _extractMathExpression(String raw) {
    final lines = raw.split(RegExp(r'[\n\r]+')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final candidates = <String>[];
    for (final line in lines) {
      var s = line
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('−', '-')
          .replaceAll('–', '-')
          .replaceAll(' ', '');
      // Keep math-like chars only
      s = RegExp(r'[0-9+\-*/().^%]+').allMatches(s).map((m) => m.group(0)!).join();
      if (s.isEmpty) continue;
      // Must contain at least a digit and an operator or be a number expression
      final hasDigit = RegExp(r'\d').hasMatch(s);
      final hasOp = RegExp(r'[+\-*/^%()]').hasMatch(s);
      if (hasDigit && (hasOp || s.length > 1)) {
        // normalize back to app symbols
        s = s.replaceAll('*', '×').replaceAll('/', '÷');
        candidates.add(s);
      }
    }
    if (candidates.isEmpty) return '';
    // Prefer the longest candidate (usually the full expression)
    candidates.sort((a, b) => b.length.compareTo(a.length));
    return candidates.first;
  }

  Future<void> _listenAndApply() async {
    if (_isListening) return;
    final notifier = ref.read(calculatorProvider.notifier);
    final recognized = ValueNotifier<String>('');
    final soundLevel = ValueNotifier<double>(0.0);
    String? initError;
    try {
      _voiceAvailable = await _speech.initialize(
        onError: (e) {
          initError = e.errorMsg;
        },
        onStatus: (status) {
          if (!mounted) return;
          if (status == 'done' || status == 'notListening') {
            setState(() => _isListening = false);
          }
        },
      );
    } catch (e) {
      initError = e.toString();
      _voiceAvailable = false;
    }
    if (!mounted) return;
    if (!_voiceAvailable) {
      final msg = (initError != null && initError!.trim().isNotEmpty)
          ? 'Voice recognition unavailable: $initError'
          : 'Voice recognition is not available on this device. Check microphone permission and speech service.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }

    setState(() => _isListening = true);

    try {
      await _speech.listen(
        onSoundLevelChange: (level) {
          // level is typically 0-10 on Android; normalize loosely
          soundLevel.value = level.clamp(0, 10).toDouble();
        },
        onResult: (result) {
          recognized.value = result.recognizedWords;
          if (result.finalResult) {
            final expr = _normalizeSpokenMath(recognized.value);
            if (expr.isNotEmpty) {
              notifier.insertText(expr);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Heard: "${recognized.value}" → $expr')),
                );
              }
            } else if (recognized.value.trim().isNotEmpty && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Could not understand: "${recognized.value}"')),
              );
            }
          }
        },
        listenFor: const Duration(seconds: 20),
        pauseFor: const Duration(seconds: 4),
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: stt.ListenMode.confirmation,
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isListening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start voice recognition: $e')),
        );
      }
      return;
    }

    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      builder: (sheetContext) {
        return _VoiceListeningSheet(
          recognized: recognized,
          soundLevel: soundLevel,
          onDone: () async {
            await _speech.stop();
            if (sheetContext.mounted) Navigator.pop(sheetContext);
          },
          onCancel: () async {
            await _speech.cancel();
            if (sheetContext.mounted) Navigator.pop(sheetContext);
          },
        );
      },
    );

    try {
      if (_speech.isListening) await _speech.stop();
    } catch (_) {}
    recognized.dispose();
    soundLevel.dispose();
    if (mounted) setState(() => _isListening = false);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  void _syncOrientation(bool isScientific) {
    if (_lastScientific == isScientific) return;
    _lastScientific = isScientific;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (isScientific) {
        SystemChrome.setPreferredOrientations(const [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
      } else {
        SystemChrome.setPreferredOrientations(const [
          DeviceOrientation.portraitUp,
        ]);
      }
    });
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final key = event.logicalKey;
    final char = event.character;
    final notifier = ref.read(calculatorProvider.notifier);

    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        char == '=') {
      notifier.evaluate();
      return;
    }
    if (key == LogicalKeyboardKey.backspace) {
      notifier.delete();
      return;
    }
    if (key == LogicalKeyboardKey.escape) {
      notifier.clearAll();
      return;
    }
    if (key == LogicalKeyboardKey.delete) {
      notifier.clearAll();
      return;
    }

    if (char == null) return;
    if (RegExp(r'^[0-9.]$').hasMatch(char)) {
      notifier.input(char);
      return;
    }
    switch (char) {
      case '+':
        notifier.input('+');
        break;
      case '-':
        notifier.input('-');
        break;
      case '*':
        notifier.input('×');
        break;
      case '/':
        notifier.input('÷');
        break;
      case '%':
        notifier.input('%');
        break;
      case '^':
        notifier.input('^');
        break;
      case '(':
        notifier.input('(');
        break;
      case ')':
        notifier.input(')');
        break;
      case '!':
        notifier.inputFactorial();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final calc = ref.watch(calculatorProvider);
    final notifier = ref.read(calculatorProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    _syncOrientation(calc.isScientific);

    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        body: AmbientBackground(
          gradientKey: settings.backgroundGradient,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 2, 10, 2),
              child: Column(
                children: [
                  _TopBar(
                    isDark: isDark,
                    isScientific: calc.isScientific,
                    onToggleScientific: notifier.toggleScientificMode,
                    onHistory: () async {
                      await ref.read(historyProvider.notifier).load();
                      if (!context.mounted) return;
                      final entry = await Navigator.of(context).push(
                        PageRouteBuilder(
                          transitionDuration: const Duration(milliseconds: 420),
                          reverseTransitionDuration: const Duration(
                            milliseconds: 320,
                          ),
                          pageBuilder: (context, anim, sec) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position:
                                  Tween<Offset>(
                                    begin: const Offset(0.04, 0),
                                    end: Offset.zero,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: anim,
                                      curve: Curves.easeOutCubic,
                                    ),
                                  ),
                              child: const HistoryScreen(),
                            ),
                          ),
                        ),
                      );
                      if (entry is CalculationEntry) {
                        notifier.applyHistoryEntry(entry);
                      }
                    },
                    onSettings: () {
                      Navigator.of(context).push(
                        PageRouteBuilder(
                          transitionDuration: const Duration(milliseconds: 420),
                          reverseTransitionDuration: const Duration(
                            milliseconds: 320,
                          ),
                          pageBuilder: (context, anim, sec) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position:
                                  Tween<Offset>(
                                    begin: const Offset(0.04, 0),
                                    end: Offset.zero,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: anim,
                                      curve: Curves.easeOutCubic,
                                    ),
                                  ),
                              child: const SettingsScreen(),
                            ),
                          ),
                        ),
                      );
                    },
                    onThemeToggle: () {
                      final next = isDark ? ThemeMode.light : ThemeMode.dark;
                      ref.read(settingsProvider.notifier).setThemeMode(next);
                    },
                    onQuickHistory: () => _showQuickHistory(context),
                  ),
                  const SizedBox(height: 2),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isLandscape = constraints.maxWidth > 700;
                        final isScientific = calc.isScientific;
                        final displayHeight = isLandscape
                            ? (constraints.maxHeight * 0.16).clamp(56.0, 84.0)
                            : (isScientific
                                ? (constraints.maxHeight * 0.20).clamp(110.0, 150.0)
                                : (constraints.maxHeight * 0.28).clamp(140.0, 190.0));

                        return Column(
                          children: [
                            AnimatedContainer(
                              duration: Duration(milliseconds: settings.animationsEnabled && !settings.reducedMotion ? 250 : 0),
                              curve: Curves.easeOutCubic,
                              height: displayHeight,
                              child: GestureDetector(
                                onLongPress: () async {
                                  await notifier.copyResult();
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Result copied to clipboard',
                                      ),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                },
                                child: CalculatorDisplay(
                                  expression: calc.expression,
                                  result: calc.result,
                                  error: calc.error,
                                  angleModeLabel:
                                      calc.angleMode == AngleMode.deg
                                      ? 'DEG'
                                      : 'RAD',
                                  hasMemory: calc.hasMemory,
                                ),
                              ),
                            ),
                            if (!isLandscape && !calc.isScientific)
                              Padding(
                                padding: const EdgeInsets.only(top: 2, bottom: 4),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    GestureDetector(
                                      onTap: _listenAndApply,
                                      behavior: HitTestBehavior.opaque,
                                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                                        Icon(Icons.mic_none_rounded, size: 14, color: (isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary).withValues(alpha: 0.85)),
                                        const SizedBox(width: 4),
                                        Text('Swipe right: voice', style: TextStyle(fontSize: 11, color: (isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary).withValues(alpha: 0.85))),
                                      ]),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      child: Text('•', style: TextStyle(fontSize: 11, color: (isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary).withValues(alpha: 0.6))),
                                    ),
                                    GestureDetector(
                                      onTap: _scanProblem,
                                      behavior: HitTestBehavior.opaque,
                                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                                        Icon(Icons.document_scanner_outlined, size: 14, color: (isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary).withValues(alpha: 0.85)),
                                        const SizedBox(width: 4),
                                        Text('Swipe left: scan', style: TextStyle(fontSize: 11, color: (isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary).withValues(alpha: 0.85))),
                                      ]),
                                    ),
                                  ],
                                ),
                              )
                            else
                              const SizedBox(height: 2),
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onHorizontalDragEnd: (details) {
                                  final v = details.primaryVelocity ?? 0;
                                  if (isLandscape || calc.isScientific) return;
                                  if (v > 350) {
                                    _listenAndApply();
                                  } else if (v < -350) {
                                    _scanProblem();
                                  }
                                },
                                child: AnimatedSwitcher(
                                  duration: Duration(
                                    milliseconds: settings.animationsEnabled
                                        ? 300
                                        : 0,
                                  ),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  child: CalculatorKeypad(
                                    key: ValueKey(
                                      'keypad-${calc.isScientific}-$isLandscape',
                                    ),
                                    state: calc,
                                    notifier: notifier,
                                    isLandscape: isLandscape,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showQuickHistory(BuildContext context) async {
    final notifier = ref.read(calculatorProvider.notifier);
    await ref.read(historyProvider.notifier).load();
    if (!context.mounted) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final history = ref.watch(historyProvider);
            final entries = history.entries.take(8).toList();
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: GlassContainer(
                borderRadius: 28,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                blur: 24,
                color: isDark
                    ? const Color(0xFF141B30).withValues(alpha: 0.82)
                    : Colors.white.withValues(alpha: 0.85),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    height: 360,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 42,
                            height: 4,
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white24 : Colors.black12,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Text(
                              'Recent Calculations',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(context);
                                await ref.read(historyProvider.notifier).load();
                                if (!context.mounted) return;
                                final entry = await Navigator.of(context)
                                    .push<CalculationEntry>(
                                      MaterialPageRoute(
                                        builder: (_) => const HistoryScreen(),
                                      ),
                                    );
                                if (entry != null) {
                                  notifier.applyHistoryEntry(entry);
                                }
                              },
                              child: const Text('See all'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (entries.isEmpty)
                          Expanded(
                            child: Center(
                              child: Text(
                                'No calculations yet',
                                style: TextStyle(
                                  color: isDark
                                      ? AppPalette.darkTextSecondary
                                      : AppPalette.lightTextSecondary,
                                ),
                              ),
                            ),
                          )
                        else
                          Expanded(
                            child: ListView.separated(
                              itemCount: entries.length,
                              separatorBuilder: (_, _) => Divider(
                                height: 1,
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.06)
                                    : Colors.black.withValues(alpha: 0.06),
                              ),
                              itemBuilder: (context, index) {
                                final e = entries[index];
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 2,
                                  ),
                                  title: Text(
                                    e.expression,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isDark
                                          ? AppPalette.darkTextSecondary
                                          : AppPalette.lightTextSecondary,
                                    ),
                                  ),
                                  subtitle: Text(
                                    e.result,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF17213A),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 20,
                                    ),
                                  ),
                                  trailing: Icon(
                                    Icons.north_west_rounded,
                                    size: 18,
                                    color: isDark
                                        ? AppPalette.darkTextSecondary
                                        : AppPalette.lightTextSecondary,
                                  ),
                                  onTap: () {
                                    notifier.applyHistoryEntry(e);
                                    Navigator.pop(context);
                                  },
                                );
                              },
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
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  final bool isDark;
  final bool isScientific;
  final VoidCallback onToggleScientific;
  final VoidCallback onHistory;
  final VoidCallback onSettings;
  final VoidCallback onThemeToggle;
  final VoidCallback onQuickHistory;

  const _TopBar({
    required this.isDark,
    required this.isScientific,
    required this.onToggleScientific,
    required this.onHistory,
    required this.onSettings,
    required this.onThemeToggle,
    required this.onQuickHistory,
  });

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.of(context).size.width > MediaQuery.of(context).size.height;
    final size = compact ? 32.0 : 42.0;
    return Row(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: AppPalette.accentGradient,
            boxShadow: [
              BoxShadow(
                color: AppPalette.electricBlue.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              'assets/icons/calcula.png',
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const Spacer(),
        _TopIconButton(
          icon: isScientific ? Icons.calculate_rounded : Icons.calculate_outlined,
          tooltip: 'Scientific mode',
          active: isScientific,
          onTap: onToggleScientific,
        ),
        const SizedBox(width: 8),
        _TopIconButton(
          icon: Icons.history_rounded,
          tooltip: 'History',
          onTap: onHistory,
        ),
        const SizedBox(width: 8),
        _TopIconButton(
          icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          tooltip: 'Toggle theme',
          onTap: onThemeToggle,
        ),
        const SizedBox(width: 8),
        _TopIconButton(
          icon: Icons.settings_rounded,
          tooltip: 'Settings',
          onTap: onSettings,
        ),
      ],
    );
  }
}

class _TopIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;
  const _TopIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final compact =
        MediaQuery.of(context).size.width > MediaQuery.of(context).size.height;
    final s = compact ? 32.0 : 42.0;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: active
                ? (isDark
                      ? AppPalette.electricBlue.withValues(alpha: 0.18)
                      : AppPalette.lightPrimary.withValues(alpha: 0.10))
                : (isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.white.withValues(alpha: 0.7)),
            border: Border.all(
              color: active
                  ? (isDark
                        ? AppPalette.electricBlue.withValues(alpha: 0.35)
                        : AppPalette.lightPrimary.withValues(alpha: 0.25))
                  : (isDark
                        ? Colors.white.withValues(alpha: 0.10)
                        : Colors.white.withValues(alpha: 0.8)),
            ),
          ),
          child: Icon(
            icon,
            size: 20,
            color: active
                ? (isDark ? const Color(0xFFAEC4FF) : AppPalette.lightPrimary)
                : (isDark
                      ? AppPalette.darkTextPrimary
                      : AppPalette.lightTextPrimary),
          ),
        ),
      ),
    );
  }
}


class _VoiceListeningSheet extends StatefulWidget {
  final ValueNotifier<String> recognized;
  final ValueNotifier<double> soundLevel;
  final Future<void> Function() onDone;
  final Future<void> Function() onCancel;

  const _VoiceListeningSheet({
    required this.recognized,
    required this.soundLevel,
    required this.onDone,
    required this.onCancel,
  });

  @override
  State<_VoiceListeningSheet> createState() => _VoiceListeningSheetState();
}

class _VoiceListeningSheetState extends State<_VoiceListeningSheet> with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
    _waveController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final panel = isDark ? const Color(0xFF141B30) : Colors.white.withValues(alpha: 0.96);
    final border = isDark ? Colors.white.withValues(alpha: 0.10) : Colors.white.withValues(alpha: 0.8);
    final textColor = isDark ? Colors.white : const Color(0xFF17213A);
    final sub = isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.10), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 42, height: 4, decoration: BoxDecoration(color: sub.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(99))),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: ValueListenableBuilder<double>(
              valueListenable: widget.soundLevel,
              builder: (context, level, _) {
                final amp = (level / 10).clamp(0.0, 1.0);
                return AnimatedBuilder(
                  animation: Listenable.merge([_pulseController, _waveController]),
                  builder: (context, _) {
                    final pulse = 0.92 + (_pulseController.value * 0.10) + (amp * 0.10);
                    final glow = 0.16 + (_pulseController.value * 0.10) + (amp * 0.18);
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 128 * pulse,
                          height: 128 * pulse,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppPalette.electricBlue.withValues(alpha: glow),
                                AppPalette.purple.withValues(alpha: glow * 0.45),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        Container(
                          width: 92 + (amp * 10),
                          height: 92 + (amp * 10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppPalette.electricBlue.withValues(alpha: 0.08),
                            border: Border.all(color: AppPalette.electricBlue.withValues(alpha: 0.18 + (amp * 0.12))),
                          ),
                        ),
                        Transform.scale(
                          scale: pulse,
                          child: Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppPalette.accentGradient,
                              boxShadow: [
                                BoxShadow(color: AppPalette.electricBlue.withValues(alpha: 0.30 + (amp * 0.25)), blurRadius: 22 + (amp * 10), offset: const Offset(0, 8)),
                              ],
                            ),
                            child: const Icon(Icons.mic_rounded, color: Colors.white, size: 30),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 48,
            child: ValueListenableBuilder<double>(
              valueListenable: widget.soundLevel,
              builder: (context, level, _) {
                final amp = (level / 10).clamp(0.0, 1.0);
                return AnimatedBuilder(
                  animation: _waveController,
                  builder: (context, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(20, (i) {
                        final t = _waveController.value * 2 * math.pi;
                        final phase = (i / 20) * 2 * math.pi;
                        final base = (math.sin(t + phase) + 1) / 2;
                        final detail = (math.sin((t * 1.6) + phase * 1.8) + 1) / 2;
                        final idle = 6 + (base * 8) + (detail * 4);
                        final active = 10 + (base * 18) + (detail * 16);
                        final h = idle + ((active - idle) * (0.25 + (amp * 0.75)));
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 90),
                            curve: Curves.easeOut,
                            width: 4,
                            height: h,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  AppPalette.electricBlue.withValues(alpha: 0.30 + (amp * 0.25)),
                                  AppPalette.purple.withValues(alpha: 0.75),
                                  AppPalette.pinkGlow.withValues(alpha: 0.35 + (amp * 0.35)),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Text('Listening…', style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('Say a calculation like “12 plus 5 times 3”', style: TextStyle(color: sub, fontSize: 13), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ValueListenableBuilder<String>(
            valueListenable: widget.recognized,
            builder: (context, value, _) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF3F6FD),
                  border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFDDE6F8)),
                ),
                child: Text(
                  value.isEmpty ? 'Heard text will appear here…' : value,
                  style: TextStyle(color: value.isEmpty ? sub : textColor, fontSize: 14, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(onPressed: () { widget.onDone(); }, child: const Text('Done')),
              const SizedBox(width: 8),
              TextButton(onPressed: () { widget.onCancel(); }, child: const Text('Cancel')),
            ],
          ),
        ],
      ),
    );
  }
}
