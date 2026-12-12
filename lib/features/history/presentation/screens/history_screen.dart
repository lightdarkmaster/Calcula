import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/color_palette.dart';
import '../../../../shared/models/calculation_entry.dart';
import '../../../../shared/widgets/ambient_background.dart';
import '../../../../shared/widgets/glass_container.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/history_provider.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(historyProvider.notifier).load());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(historyProvider);
    final notifier = ref.read(historyProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final grouped = _groupByDate(state.entries);

    return Scaffold(
      body: AmbientBackground(
        gradientKey: settings.backgroundGradient,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _RoundIconButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'History',
                        style: Theme.of(
                          context,
                        ).textTheme.headlineMedium?.copyWith(fontSize: 30),
                      ),
                    ),
                    _RoundIconButton(
                      icon: state.newestFirst
                          ? Icons.south_rounded
                          : Icons.north_rounded,
                      tooltip: state.newestFirst
                          ? 'Newest first'
                          : 'Oldest first',
                      onTap: notifier.toggleSort,
                    ),
                    const SizedBox(width: 8),
                    _RoundIconButton(
                      icon: Icons.delete_sweep_rounded,
                      tooltip: 'Clear all',
                      onTap: () => _confirmClear(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GlassContainer(
                  borderRadius: 18,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        color: isDark
                            ? AppPalette.darkTextSecondary
                            : AppPalette.lightTextSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: notifier.setQuery,
                          decoration: const InputDecoration(
                            hintText: 'Search expression or result',
                            border: InputBorder.none,
                          ),
                          style: TextStyle(
                            color: isDark
                                ? AppPalette.darkTextPrimary
                                : AppPalette.lightTextPrimary,
                          ),
                        ),
                      ),
                      if (state.query.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            notifier.setQuery('');
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        selected: state.modeFilter == 'all',
                        onTap: () => notifier.setModeFilter('all'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Standard',
                        selected: state.modeFilter == 'standard',
                        onTap: () => notifier.setModeFilter('standard'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Scientific',
                        selected: state.modeFilter == 'scientific',
                        onTap: () => notifier.setModeFilter('scientific'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: state.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : state.entries.isEmpty
                      ? _EmptyHistory(isDark: isDark)
                      : ListView.builder(
                          itemCount: grouped.length,
                          itemBuilder: (context, index) {
                            final section = grouped[index];
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    4,
                                    10,
                                    4,
                                    10,
                                  ),
                                  child: Text(
                                    section.label,
                                    style: TextStyle(
                                      color: isDark
                                          ? AppPalette.darkTextSecondary
                                          : AppPalette.lightTextSecondary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                                ...section.items.map(
                                  (entry) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Dismissible(
                                      key: ValueKey(
                                        'history-${entry.id}-${entry.createdAt.millisecondsSinceEpoch}',
                                      ),
                                      direction: DismissDirection.endToStart,
                                      background: Container(
                                        alignment: Alignment.centerRight,
                                        padding: const EdgeInsets.only(
                                          right: 20,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppPalette.error.withValues(
                                            alpha: 0.2,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.delete_rounded,
                                          color: AppPalette.error,
                                        ),
                                      ),
                                      onDismissed: (_) {
                                        if (entry.id != null)
                                          notifier.deleteEntry(entry.id!);
                                      },
                                      child: _HistoryCard(
                                        entry: entry,
                                        isDark: isDark,
                                        onTap: () =>
                                            Navigator.pop(context, entry),
                                        onCopy: () async {
                                          await Clipboard.setData(
                                            ClipboardData(text: entry.result),
                                          );
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text('Result copied'),
                                              duration: Duration(seconds: 1),
                                            ),
                                          );
                                        },
                                        onDelete: () {
                                          if (entry.id != null)
                                            notifier.deleteEntry(entry.id!);
                                        },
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
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final notifier = ref.read(historyProvider.notifier);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text(
          'This will permanently delete all saved calculations.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppPalette.error),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await notifier.clearAll();
    }
  }

  List<_HistorySection> _groupByDate(List<CalculationEntry> entries) {
    final map = <String, List<CalculationEntry>>{};
    final order = <String>[];
    for (final e in entries) {
      final label = _dateLabel(e.createdAt);
      if (!map.containsKey(label)) {
        map[label] = [];
        order.add(label);
      }
      map[label]!.add(e);
    }
    return order.map((k) => _HistorySection(label: k, items: map[k]!)).toList();
  }

  String _dateLabel(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(date).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('MMMM d, yyyy').format(dt);
  }
}

class _HistorySection {
  final String label;
  final List<CalculationEntry> items;
  const _HistorySection({required this.label, required this.items});
}

class _HistoryCard extends StatelessWidget {
  final CalculationEntry entry;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onCopy;
  final VoidCallback onDelete;

  const _HistoryCard({
    required this.entry,
    required this.isDark,
    required this.onTap,
    required this.onCopy,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('hh:mm a').format(entry.createdAt);
    return GlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _MetaPill(
                  label: entry.calculationMode == 'scientific'
                      ? 'Scientific'
                      : 'Standard',
                ),
                const SizedBox(width: 6),
                _MetaPill(label: entry.angleMode.toUpperCase()),
                const Spacer(),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? AppPalette.darkTextSecondary
                        : AppPalette.lightTextSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              entry.expression,
              style: TextStyle(
                color: isDark
                    ? AppPalette.darkTextSecondary
                    : AppPalette.lightTextSecondary,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    entry.result,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF17213A),
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy_rounded, size: 20),
                  tooltip: 'Copy result',
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  tooltip: 'Delete',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  const _MetaPill({required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.white.withValues(alpha: 0.8),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.10)
              : Colors.white.withValues(alpha: 0.9),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: isDark
              ? AppPalette.darkTextSecondary
              : AppPalette.lightTextSecondary,
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: selected ? AppPalette.accentGradient : null,
          color: selected
              ? null
              : (isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.white.withValues(alpha: 0.7)),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : (isDark
                      ? Colors.white.withValues(alpha: 0.10)
                      : Colors.white.withValues(alpha: 0.8)),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? Colors.white
                : (isDark
                      ? AppPalette.darkTextSecondary
                      : AppPalette.lightTextSecondary),
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final btn = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.white.withValues(alpha: 0.7),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.10)
                : Colors.white.withValues(alpha: 0.8),
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isDark ? Colors.white : AppPalette.lightTextPrimary,
        ),
      ),
    );
    if (tooltip != null) return Tooltip(message: tooltip!, child: btn);
    return btn;
  }
}

class _EmptyHistory extends StatelessWidget {
  final bool isDark;
  const _EmptyHistory({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppPalette.electricBlue.withValues(alpha: 0.25),
                  AppPalette.purple.withValues(alpha: 0.20),
                ],
              ),
            ),
            child: const Icon(
              Icons.history_rounded,
              size: 42,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No calculations yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Your calculation history will appear here.\nStart calculating to build your history.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark
                  ? AppPalette.darkTextSecondary
                  : AppPalette.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
