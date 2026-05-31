import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:genui/genui.dart' as genui;
import 'package:logging/logging.dart';
import 'ui/widgets/city_explorer_view.dart';

void main() {
  // Configure internal GenUI logging for workshop visibility
  genui.configureLogging(
    level: Level.ALL,
    logCallback: (level, message) {
      dev.log(message, name: 'GenUI.Engine', level: level.value);
    },
  );

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GenUI City Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.light,
        ),
      ),
      home: const CityExplorerView(),
    );
  }
}
