import 'package:flutter/material.dart';
import 'routes.dart';
import 'theme.dart';

class AtomixApp extends StatelessWidget {
  const AtomixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ATOMIX',
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}
