import 'package:flutter/material.dart';
import 'models/user_profile.dart';
import 'screens/welcome_screen.dart';
import 'theme/joggie_theme.dart';

void main() {
  runApp(const JoggieApp());
}

class JoggieApp extends StatefulWidget {
  const JoggieApp({super.key});

  @override
  State<JoggieApp> createState() => _JoggieAppState();
}

class _JoggieAppState extends State<JoggieApp> {
  final UserProfileState _profileState = UserProfileState();

  @override
  void dispose() {
    _profileState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return JoggieStateScope(
      state: _profileState,
      child: MaterialApp(
        title: 'Joggie Fitness',
        debugShowCheckedModeBanner: false,
        theme: JoggieTheme.light,
        home: const WelcomeScreen(),
      ),
    );
  }
}
