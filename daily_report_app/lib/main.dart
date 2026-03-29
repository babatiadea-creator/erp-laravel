import "package:flutter/material.dart";
import "screens/daily_report_screen.dart";
import "services/api_service.dart";

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Daily Report App",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: DailyReportScreen(
        apiService: ApiService(
          baseUrl: "http://10.0.2.2:8000", // For Android emulator
          // baseUrl: "http://localhost:8000", // For iOS simulator
        ),
      ),
    );
  }
}
