import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_shell.dart';
import 'state/expense_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final store = ExpenseStore();
  await store.load();

  runApp(ExpenseNoteApp(store: store));
}

class ExpenseNoteApp extends StatelessWidget {
  const ExpenseNoteApp({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return MaterialApp(
          title: 'JoeMint',
          debugShowCheckedModeBanner: false,
          themeMode: store.themeMode,
          theme: AppTheme.build(
            brightness: Brightness.light,
            palette: store.palette,
          ),
          darkTheme: AppTheme.build(
            brightness: Brightness.dark,
            palette: store.palette,
          ),
          home: HomeShell(store: store),
        );
      },
    );
  }
}
