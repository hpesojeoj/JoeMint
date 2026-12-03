import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../state/expense_store.dart';
import '../widgets/expense_sheet.dart';
import '../widgets/glass_surface.dart';
import 'history_tab.dart';
import 'insights_tab.dart';
import 'overview_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  static const _navItems = [
    NavDestinationItem(
      label: 'Overview',
      icon: Icons.space_dashboard_outlined,
      selectedIcon: Icons.space_dashboard_rounded,
    ),
    NavDestinationItem(
      label: 'History',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long_rounded,
    ),
    NavDestinationItem(
      label: 'Insights',
      icon: Icons.pie_chart_outline_rounded,
      selectedIcon: Icons.pie_chart_rounded,
    ),
  ];

  Future<void> _deleteWithUndo(Expense expense) async {
    final removed = await widget.store.removeExpense(expense.id);
    if (removed == null || !mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed "${removed.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => widget.store.addExpense(removed),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        return Scaffold(
          extendBody: true,
          body: AmbientBlurBackground(
            child: SafeArea(
              bottom: false,
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  OverviewTab(
                    store: widget.store,
                    onViewAllHistory: () => setState(() => _selectedIndex = 1),
                    onDeleteWithUndo: _deleteWithUndo,
                  ),
                  HistoryTab(
                    store: widget.store,
                    onDeleteWithUndo: _deleteWithUndo,
                  ),
                  InsightsTab(
                    store: widget.store,
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BlurredPillNavBar(
                    selectedIndex: _selectedIndex,
                    onSelected: (index) => setState(() => _selectedIndex = index),
                    items: _navItems,
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: scheme.primary.withValues(alpha: 0.35),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: FloatingActionButton.extended(
                      onPressed: () => showExpenseEditorSheet(
                        context: context,
                        store: widget.store,
                      ),
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text(
                        'Note',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
