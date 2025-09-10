import 'package:flutter/material.dart';

final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  cardColor: Colors.grey,
  focusColor: Colors.black,
  dialogBackgroundColor: Colors.green.shade100,
  iconTheme: IconThemeData(color: Colors.blue.shade900),
  primaryIconTheme: IconThemeData(color: Color.fromARGB(255, 4, 139, 8)),
  scaffoldBackgroundColor: Colors.white,
  buttonTheme: ButtonThemeData(buttonColor: Colors.blue.shade900),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.blue,
    foregroundColor: Colors.white,
  ),
  textTheme: TextTheme(
    bodyMedium: TextStyle(color: Colors.black),
    headlineMedium: TextStyle(color: Colors.white),
    labelMedium: TextStyle(color: Color.fromARGB(255, 4, 139, 8)),
    labelSmall: TextStyle(color: Colors.red.shade700),
  ),
);

final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  focusColor: Colors.white,
  dialogBackgroundColor: Colors.black,
  buttonTheme: ButtonThemeData(buttonColor: Colors.blue[400]),
  primaryIconTheme: IconThemeData(color: Colors.white),
  iconTheme: IconThemeData(color: Colors.blue[400]),
  cardColor: Colors.grey.shade800,
  scaffoldBackgroundColor: Color.fromARGB(1, 44, 45, 45),
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.grey[900], // better dark tone
    foregroundColor: Colors.white,
    elevation: 0, // Optional: for flat UI look
  ),
  textTheme: const TextTheme(
    bodyMedium: TextStyle(color: Colors.white),
    headlineMedium: TextStyle(color: Colors.white),
    labelMedium: TextStyle(color: Colors.white),
    labelSmall: TextStyle(color: Colors.white),
  ),
);
