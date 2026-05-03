import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/menu_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MarioPacManApp());
}

class MarioPacManApp extends StatelessWidget {
  const MarioPacManApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mario Pac-Man',
      theme: ThemeData(
        primarySwatch: Colors.red,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: const Color(0xFF5C94FC),
      ),
      home: const MenuScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
