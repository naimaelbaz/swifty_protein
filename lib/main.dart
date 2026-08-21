import 'package:flutter/material.dart';
// import 'views/protein_viewer.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
import 'views/welcome_screen.dart';
import 'views/menu_component.dart';
import 'theme/theme_controller.dart';
void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        return MaterialApp(
          title: 'Swifty Protein',
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: currentMode,
          home: const WelcomeScreen(),
        );
      },
    );
  }
}