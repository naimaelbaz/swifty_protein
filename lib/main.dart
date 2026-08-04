import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
import 'package:swifty_protain/views/protein_viewer.dart';
// import 'firebase_options.dart';

void main() async {
  // WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Swifty Protein',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: ProteinViewer(),
        )
      ),
    );
  }
}
