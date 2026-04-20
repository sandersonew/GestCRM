import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestcrm/app.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  // Garante a inicialização dos bindings para o SQLite
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializa formatação de data para pt_BR
  await initializeDateFormatting('pt_BR', null);
  
  runApp(
    const ProviderScope(
      child: GestCRMApp(),
    ),
  );
}
