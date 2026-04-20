class PhoneValidator {
  /// Valida se o telefone tem pelo menos 10 dígitos (considerando DDD + número)
  /// Remove caracteres não numéricos para a contagem
  static String? validate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Telefone é obrigatório';
    }

    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    
    if (digitsOnly.length < 10) {
      return 'Informe um telefone válido com DDD';
    }

    return null;
  }

  /// Formata para o padrão E.164 (ex: +5527999998888)
  static String formatToE164(String phone) {
    String digits = phone.replaceAll(RegExp(r'\D'), '');
    if (!digits.startsWith('55')) {
      digits = '55$digits';
    }
    return '+$digits';
  }
}
