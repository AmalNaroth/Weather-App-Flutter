import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/theme.dart';
import 'package:weather_app/weather_screen.dart';

void main(List<String> args) {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (context) => CustomTheme(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<CustomTheme>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(
        useMaterial3: true
      ),
      darkTheme: ThemeData.dark(
        useMaterial3: true
      ),
      themeMode: themeProvider.isLightTheme ? ThemeMode.light : ThemeMode.dark,
      home: const WeatherScreen(),
    );
  }
}
