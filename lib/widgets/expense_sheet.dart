import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../state/expense_store.dart';

Future<void> showExpenseEditorSheet({
  required BuildContext context,
  required ExpenseStore store,
  Expense? existing,
  ExpenseCategory? initialCategory,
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
    builder: (context) => _ExpenseEditorSheet(
      store: store,
      existing: existing,
      initialCategory: initialCategory,
    ),
  );
}

class _ExpenseEditorSheet extends StatefulWidget {
  const _ExpenseEditorSheet({
    required this.store,
    this.existing,
    this.initialCategory,
  });

  final ExpenseStore store;
  final Expense? existing;
  final ExpenseCategory? initialCategory;

  @override
  State<_ExpenseEditorSheet> createState() => _ExpenseEditorSheetState();
}

class _ExpenseEditorSheetState extends State<_ExpenseEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late ExpenseCategory _category;
  late PaymentMethod _paymentMethod;
  late DateTime _selectedDate;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing != null
          ? (existing.amount % 1 == 0
              ? existing.amount.toStringAsFixed(0)
              : existing.amount.toStringAsFixed(2))
          : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    _category =
        existing?.category ?? widget.initialCategory ?? ExpenseCategory.food;
    _paymentMethod = existing?.paymentMethod ?? PaymentMethod.card;
    _selectedDate = existing?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _addQuickAmount(double delta) {
    final current = double.tryParse(_amountController.text.trim()) ?? 0;
    final next = current + delta;
    _amountController.text =
        next % 1 == 0 ? next.toStringAsFixed(0) : next.toStringAsFixed(2);
    setState(() {});
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 1),
    );
    if (picked == null) return;
    setState(() {
      _selectedDate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedDate.hour,
        _selectedDate.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.parse(_amountController.text.trim());
    final title = _titleController.text.trim();
    final note = _noteController.text.trim();

    if (_isEditing) {
      await widget.store.updateExpense(
        widget.existing!.copyWith(
          title: title,
          amount: amount,
          category: _category,
          date: _selectedDate,
          paymentMethod: _paymentMethod,
          note: note,
        ),
      );
    } else {
      await widget.store.addExpense(
        Expense(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: title,
          amount: amount,
          category: _category,
          date: _selectedDate,
          paymentMethod: _paymentMethod,
          note: note,
        ),
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final now = DateTime.now();
    final isToday = DateUtils.isSameDay(_selectedDate, now);
    final isYesterday = DateUtils.isSameDay(
      _selectedDate,
      now.subtract(const Duration(days: 1)),
    );

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                (isDark ? const Color(0xFF1A1D29) : Colors.white)
                    .withValues(alpha: isDark ? 0.88 : 0.90),
                (isDark ? const Color(0xFF11131C) : const Color(0xFFF6F7FC))
                    .withValues(alpha: isDark ? 0.94 : 0.96),
              ],
            ),
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: isDark ? 0.18 : 0.9),
                width: 1.4,
              ),
            ),
          ),
          padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      _isEditing ? 'Edit Expense' : 'Note an Expense',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    if (_isEditing) ...[
                      IconButton.filledTonal(
                        onPressed: () async {
                          await widget.store.removeExpense(widget.existing!.id);
                          if (context.mounted) Navigator.of(context).pop();
                        },
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: scheme.error,
                        ),
                        tooltip: 'Delete expense',
                      ),
                      const SizedBox(width: 6),
                    ],
                    IconButton.filledTonal(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Close',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [

                    // Expressive Amount Input Card
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer.withValues(
                          alpha: isDark ? 0.35 : 0.45,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: scheme.primary.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                widget.store.currencySymbol,
                                style: theme.textTheme.displaySmall?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  controller: _amountController,
                                  autofocus: !_isEditing,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d{0,2}'),
                                    ),
                                  ],
                                  style: theme.textTheme.displaySmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: '0.00',
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    filled: false,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  validator: (value) {
                                    final parsed = double.tryParse(
                                      value?.trim() ?? '',
                                    );
                                    if (parsed == null || parsed <= 0) {
                                      return 'Enter an amount > 0';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: (widget.store.currencySymbol == '₹' ||
                                        widget.store.currencySymbol == '¥'
                                    ? const [50.0, 100.0, 200.0, 500.0]
                                    : const [5.0, 10.0, 25.0, 50.0])
                                .map((val) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ActionChip(
                                  label: Text(
                                    '+${widget.store.currencySymbol}${val.toInt()}',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  backgroundColor: scheme.surface.withValues(
                                    alpha: isDark ? 0.5 : 0.75,
                                  ),
                                  onPressed: () => _addQuickAmount(val),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Title field
                    TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'What did you spend on?',
                        hintText: 'e.g., Coffee, Groceries, Uber...',
                        prefixIcon: Icon(Icons.edit_note_rounded),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Category selector
                    Text(
                      'Category',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ExpenseCategory.values.map((cat) {
                        final selected = cat == _category;
                        return ChoiceChip(
                          selected: selected,
                          showCheckmark: false,
                          avatar: Icon(
                            cat.icon,
                            size: 18,
                            color: selected ? Colors.white : cat.color,
                          ),
                          label: Text(cat.label),
                          selectedColor: cat.color,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                          backgroundColor: cat.color.withValues(alpha: 0.12),
                          onSelected: (_) => setState(() => _category = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Payment method & Date row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Date',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  ChoiceChip(
                                    label: const Text('Today'),
                                    selected: isToday,
                                    onSelected: (_) {
                                      setState(() => _selectedDate = DateTime.now());
                                    },
                                  ),
                                  ChoiceChip(
                                    label: const Text('Yesterday'),
                                    selected: isYesterday,
                                    onSelected: (_) {
                                      setState(
                                        () => _selectedDate = DateTime.now()
                                            .subtract(const Duration(days: 1)),
                                      );
                                    },
                                  ),
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.calendar_month_rounded,
                                      size: 16,
                                    ),
                                    label: Text(
                                      DateFormat('MMM d').format(_selectedDate),
                                    ),
                                    onPressed: _pickDate,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    Text(
                      'Payment Method',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<PaymentMethod>(
                      segments: PaymentMethod.values
                          .map(
                            (m) => ButtonSegment<PaymentMethod>(
                              value: m,
                              icon: Icon(m.icon, size: 18),
                              label: Text(m.label),
                            ),
                          )
                          .toList(),
                      selected: {_paymentMethod},
                      onSelectionChanged: (set) {
                        setState(() => _paymentMethod = set.first);
                      },
                    ),
                    const SizedBox(height: 14),

                    // Optional Note
                    TextFormField(
                      controller: _noteController,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 2,
                      minLines: 1,
                      decoration: const InputDecoration(
                        labelText: 'Note (optional)',
                        hintText: 'Any extra context...',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 20),

                    FilledButton.icon(
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      icon: Icon(
                        _isEditing ? Icons.check_rounded : Icons.add_rounded,
                      ),
                      label: Text(
                        _isEditing ? 'Update Expense' : 'Save Expense',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                        ],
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
}
