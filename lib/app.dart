import 'package:flutter/material.dart';
import 'package:gestcrm/router/app_router.dart';

class GestCRMApp extends StatelessWidget {
  const GestCRMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'GestCRM',
      debugShowCheckedModeBanner: false,
      
      // Tema claro
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      
      // Tema escuro
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      
      // Configuração de navegação
      routerConfig: appRouter,
    );
  }
}
