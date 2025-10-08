import 'package:flutter/material.dart';
import 'package:money_management_application/design.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Money management',
      home: Design(),
      debugShowCheckedModeBanner: false,
    );
  }
}
