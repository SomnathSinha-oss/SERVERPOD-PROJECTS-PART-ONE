// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'client.dart';
import 'src/screens/dashboard_screen.dart';
import 'src/theme/nav_shield_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const NavShieldApp());
}

/// Root Flutter application for NavShield anti-GPS spoofing command center.
class NavShieldApp extends StatelessWidget {
  const NavShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseDark = ThemeData.dark(useMaterial3: true);
    return MaterialApp(
      title: 'NavShield',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: baseDark.copyWith(
        scaffoldBackgroundColor: NavShieldColors.backgroundTop,
        colorScheme: const ColorScheme.dark(
          primary: NavShieldColors.electricLime,
          secondary: NavShieldColors.cobaltAccent,
          surface: NavShieldColors.cardSurface,
          error: NavShieldColors.neonCrimson,
        ),
        textTheme: NavShieldTypography.textTheme(baseDark.textTheme),
      ),
      home: const DashboardScreen(),
    );
  }
}
