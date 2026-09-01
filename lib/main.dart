import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'services/api_service.dart';
import 'services/session_controller.dart';

void main() {
  runApp(const FoodPleaseApp());
}

class FoodPleaseApp extends StatefulWidget {
  const FoodPleaseApp({super.key, this.apiService});

  final ApiService? apiService;

  @override
  State<FoodPleaseApp> createState() => _FoodPleaseAppState();
}

class _FoodPleaseAppState extends State<FoodPleaseApp> {
  late final SessionController _session;

  @override
  void initState() {
    super.initState();
    _session = SessionController(
      apiService: widget.apiService ?? HttpApiService(),
    );
  }

  @override
  Widget build(BuildContext context) {
    const brandColor = Color(0xFFF0642F);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: brandColor,
      brightness: Brightness.light,
      surface: const Color(0xFFFFFBF8),
    );

    return MaterialApp(
      title: 'FoodPlease',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFFFFBF8),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          backgroundColor: Color(0xFFFFFBF8),
          foregroundColor: Color(0xFF251A16),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFFF1E7E1)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          height: 72,
          elevation: 0,
          backgroundColor: Colors.white,
          indicatorColor: colorScheme.primaryContainer,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            return TextStyle(
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
            );
          }),
        ),
      ),
      builder: (context, child) {
        return ColoredBox(
          color: const Color(0xFFF4EEE9),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ClipRect(child: child ?? const SizedBox.shrink()),
            ),
          ),
        );
      },
      home: LoginScreen(session: _session),
    );
  }
}
