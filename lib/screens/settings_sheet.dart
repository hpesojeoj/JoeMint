import 'dart:ui';
import 'package:flutter/material.dart';
import '../state/expense_store.dart';
import '../theme/app_theme.dart';

Future<void> showSettingsSheet({
  required BuildContext context,
  required ExpenseStore store,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: true,
    isDismissible: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height -
          MediaQuery.paddingOf(context).top -
          16,
    ),
    builder: (context) => _SettingsSheet(store: store),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({required this.store});

  final ExpenseStore store;

  static const _currencies = ['₹', '\$', '€', '£', '¥'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              decoration: BoxDecoration(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(36)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    (isDark ? const Color(0xFF1A1D29) : Colors.white)
                        .withValues(alpha: isDark ? 0.88 : 0.9),
                    (isDark ? const Color(0xFF11131C) : const Color(0xFFF6F7FC))
                        .withValues(alpha: isDark ? 0.94 : 0.95),
                  ],
                ),
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withValues(alpha: isDark ? 0.18 : 0.9),
                    width: 1.4,
                  ),
                ),
              ),
              padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 5,
                          decoration: BoxDecoration(
                            color: scheme.onSurfaceVariant.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Personalize',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Currency
                      Text(
                        'Currency',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: _currencies.map((symbol) {
                          final selected = store.currencySymbol == symbol;
                          return ChoiceChip(
                            label: Text(
                              symbol,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            selected: selected,
                            onSelected: (_) =>
                                store.setCurrencySymbol(symbol),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),

                      // Theme Mode
                      Text(
                        'Appearance',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_rounded, size: 18),
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_rounded, size: 18),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_rounded, size: 18),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {store.themeMode},
                        onSelectionChanged: (s) =>
                            store.setThemeMode(s.first),
                      ),
                      const SizedBox(height: 18),

                      // Expressive Seed Palette
                      Text(
                        'Expressive Palette',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: AppSeedPalette.values.map((palette) {
                          final selected = store.palette == palette;
                          return GestureDetector(
                            onTap: () => store.setPalette(palette),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: selected
                                    ? palette.seed.withValues(alpha: 0.18)
                                    : scheme.surfaceContainerHighest
                                        .withValues(alpha: 0.35),
                                border: Border.all(
                                  color: selected
                                      ? palette.seed
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [palette.seed, palette.accent],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    palette.label,
                                    style: theme.textTheme.labelLarge,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 22),

                      // Data Actions
                      OutlinedButton.icon(
                        onPressed: store.expenses.isEmpty
                            ? null
                            : () async {
                                await store.clearAll();
                                if (context.mounted) {
                                  Navigator.of(context).pop();
                                }
                              },
                        icon: Icon(
                          Icons.delete_sweep_rounded,
                          color: scheme.error,
                        ),
                        label: Text(
                          'Clear All',
                          style: TextStyle(color: scheme.error),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
