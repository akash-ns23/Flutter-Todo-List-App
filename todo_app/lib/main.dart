import 'package:flutter/material.dart';
import 'screens/todo_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const IntentCircleTodoApp());
}

class IntentCircleTodoApp extends StatelessWidget {
  const IntentCircleTodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF5267E8);
    return MaterialApp(
      title: 'Daylist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
          surface: const Color(0xFFF8F9FE),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FE),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F9FE),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFE7E9F2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFE7E9F2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: seed, width: 1.5),
          ),
        ),
      ),
      home: const TodoPage(),
    );
  }
}
