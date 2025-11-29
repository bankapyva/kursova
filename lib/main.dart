import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'db/session_manager.dart';
import 'auth/login_screen.dart';
import 'screens/home_screen.dart';
import 'theme/theme_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionManager.init();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeManager(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeManager = Provider.of<ThemeManager>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: themeManager.isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.light(
          brightness: Brightness.light,
          primary: const Color(0xFF4A90E2),
          secondary: const Color(0xFF6A5ACD),
          surface: Colors.white,
          background: const Color(0xFFF2F7FF),
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Colors.black87,
        ),

        scaffoldBackgroundColor: const Color(0xFFF2F7FF),

        drawerTheme: const DrawerThemeData(
          backgroundColor: Color(0xFFF2F7FF), // фон Drawer такий самий
        ),

        appBarTheme: const AppBarTheme(
          foregroundColor: Colors.white,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),

        cardColor: Colors.white,
      ),

      home: SessionManager.isLoggedIn()
          ? const HomeScreen()
          : const LoginScreen(),
    );
  }
}
