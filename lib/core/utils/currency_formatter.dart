import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final _formatter = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 2,
  );

  /// Converte centavos (int) para String formatada (ex: 1000 -> R$ 10,00)
  static String formatCentavos(int? centavos) {
    if (centavos == null) return 'R\$ 0,00';
    return _formatter.format(centavos / 100);
  }

  /// Converte String (ex: "1.234,56") para centavos (int)
  static int parseToCentavos(String value) {
    if (value.isEmpty) return 0;
    
    // Remove tudo que não é dígito
    final cleanValue = value.replaceAll(RegExp(r'\D'), '');
    if (cleanValue.isEmpty) return 0;
    
    return int.parse(cleanValue);
  }
}
