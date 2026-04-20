import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestcrm/data/datasources/gestante_datasource.dart';
import 'package:gestcrm/data/repositories/gestante_repository.dart';
import 'package:gestcrm/domain/entities/gestante_entity.dart';
import 'package:gestcrm/domain/usecases/delete_gestante.dart';
import 'package:gestcrm/domain/usecases/get_all_gestantes.dart';
import 'package:gestcrm/domain/usecases/save_gestante.dart';
import 'package:gestcrm/presentation/providers/metrics_provider.dart';

// Repositório Provider
final gestanteRepositoryProvider = Provider((ref) {
  final datasource = GestanteDatasource();
  return GestanteRepository(datasource);
});

// UseCases Providers
final getAllGestantesProvider = Provider((ref) => GetAllGestantes(ref.watch(gestanteRepositoryProvider)));
final saveGestanteProvider = Provider((ref) => SaveGestante(ref.watch(gestanteRepositoryProvider)));
final deleteGestanteProvider = Provider((ref) => DeleteGestante(ref.watch(gestanteRepositoryProvider)));

// StateNotifier para a lista de gestantes
class GestantesNotifier extends StateNotifier<AsyncValue<List<Gestante>>> {
  final GetAllGestantes _getAll;
  final SaveGestante _save;
  final DeleteGestante _delete;
  final Ref _ref;

  GestantesNotifier(this._ref, this._getAll, this._save, this._delete) : super(const AsyncValue.loading()) {
    carregar();
  }

  Future<void> carregar() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _getAll());
  }

  Future<void> adicionarOuAtualizar(Gestante gestante) async {
    await _save(gestante);
    await carregar();
    // Invalida métricas para atualizar o dashboard
    _ref.invalidate(metricsProvider);
  }

  Future<void> deletar(String id) async {
    await _delete(id);
    await carregar();
    _ref.invalidate(metricsProvider);
  }

  Future<List<Gestante>> buscar(String termo) async {
    final all = state.value ?? [];
    if (termo.isEmpty) return all;
    return all.where((g) => 
      g.nome.toLowerCase().contains(termo.toLowerCase()) || 
      g.telefone.contains(termo)
    ).toList();
  }
}

final gestantesNotifierProvider = StateNotifierProvider<GestantesNotifier, AsyncValue<List<Gestante>>>((ref) {
  return GestantesNotifier(
    ref,
    ref.watch(getAllGestantesProvider),
    ref.watch(saveGestanteProvider),
    ref.watch(deleteGestanteProvider),
  );
});
