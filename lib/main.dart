import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trendz_merchant/Providers/theme_provider.dart';
import 'package:trendz_merchant/Providers/user_provider.dart';
import 'package:trendz_merchant/Services/api_services.dart';
import 'package:trendz_merchant/pages/splashScreen.dart';
import 'package:trendz_merchant/theming/light_theme.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        // Non-ChangeNotifier providers first
        Provider<ApiService>(create: (_) => ApiService()),
        
        // Then ChangeNotifier providers
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      home: const SplashScreen(),
      // home: const GettingStart(),
    );
  }
}