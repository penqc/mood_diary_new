import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/stats_page.dart';
import 'pages/history_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '心情日记',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => HomePage(),
        '/stats': (context) => StatsPage(),
        '/history': (context) => HistoryPage(),
      },
    );
  }
}