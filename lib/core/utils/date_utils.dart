import 'package:intl/intl.dart';

class AppDateUtils {
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  /// Formata um DateTime para String no padrão dd/MM/yyyy
  static String format(DateTime? date) {
    if (date == null) return 'N/A';
    return _dateFormat.format(date);
  }

  /// Converte um timestamp (int) do banco para DateTime
  static DateTime? fromTimestamp(int? timestamp) {
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  /// Converte um DateTime para timestamp (int) para o banco
  static int? toTimestamp(DateTime? date) {
    return date?.millisecondsSinceEpoch;
  }
}
