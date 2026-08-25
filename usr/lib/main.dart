import 'package:flutter/material.dart';
import 'jobs_map_screen.dart';

void main() {
  runApp(const JobMapApp());
}

class JobMapApp extends StatelessWidget {
  const JobMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JobMap',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const JobsMapScreen(),
      },
    );
  }
}
