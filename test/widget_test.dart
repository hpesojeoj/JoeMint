import 'package:expense_note/main.dart';
import 'package:expense_note/models/expense.dart';
import 'package:expense_note/state/expense_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('ExpenseNote renders overview, adds expense, and switches tabs',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ExpenseStore();
    await store.load();

    await tester.pumpWidget(ExpenseNoteApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('JoeMint'), findsOneWidget);
    expect(find.text('No expenses noted yet'), findsOneWidget);

    // Add an expense via the store
    await store.addExpense(
      Expense(
        id: 'test_1',
        title: 'Matcha Latte',
        amount: 250,
        category: ExpenseCategory.food,
        date: DateTime.now(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Matcha Latte'), findsOneWidget);
    expect(find.text('-₹250'), findsOneWidget);

    // Switch to Insights tab
    await tester.tap(find.byIcon(Icons.pie_chart_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Category Mix'), findsOneWidget);
    expect(find.text('Last 7 Days'), findsOneWidget);
  });
}
