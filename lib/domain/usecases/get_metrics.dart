import 'package:gestcrm/domain/entities/gestante_entity.dart';
import 'package:gestcrm/domain/repositories/gestante_repository_interface.dart';

class GestanteMetrics {
  final int total;
  final int novosHoje;
  final int fechadosMes;
  final int receitaMes;

  GestanteMetrics({
    required this.total,
    required this.novosHoje,
    required this.fechadosMes,
    required this.receitaMes,
  });
}

class GetMetrics {
  final IGestanteRepository _repository;

  GetMetrics(this._repository);

  Future<GestanteMetrics> call({int? month, int? year}) async {
    final all = await _repository.getAll();
    
    final now = DateTime.now();
    final targetMonth = month ?? now.month;
    final targetYear = year ?? now.year;

    // Novos HOJE
    final today = DateTime(now.year, now.month, now.day);
    final novosHoje = all.where((g) {
      final contactDate = DateTime(g.dataContato.year, g.dataContato.month, g.dataContato.day);
      return contactDate.isAtSameMomentAs(today) && g.status == StatusLead.novo;
    }).length;

    // Fechados no mês selecionado
    final fechadosMesList = all.where((g) {
      if (g.status != StatusLead.fechado || g.dataFechamento == null) return false;
      return g.dataFechamento!.month == targetMonth && g.dataFechamento!.year == targetYear;
    }).toList();

    final receitaMes = fechadosMesList.fold<int>(0, (sum, g) => sum + (g.valorFechadoCentavos ?? 0));

    return GestanteMetrics(
      total: all.length,
      novosHoje: novosHoje,
      fechadosMes: fechadosMesList.length,
      receitaMes: receitaMes,
    );
  }
}
