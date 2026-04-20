import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestcrm/domain/usecases/get_metrics.dart';
import 'package:gestcrm/presentation/providers/gestantes_provider.dart';

final selectedMonthProvider = StateProvider<int>((ref) => DateTime.now().month);
final selectedYearProvider = StateProvider<int>((ref) => DateTime.now().year);

final getMetricsProvider = Provider((ref) => GetMetrics(ref.watch(gestanteRepositoryProvider)));

final metricsProvider = FutureProvider<GestanteMetrics>((ref) async {
  // Observa a lista de gestantes. Quando ela mudar, as métricas recalculam.
  ref.watch(gestantesNotifierProvider);
  
  final month = ref.watch(selectedMonthProvider);
  final year = ref.watch(selectedYearProvider);
  
  final getMetrics = ref.watch(getMetricsProvider);
  return await getMetrics(month: month, year: year);
});
