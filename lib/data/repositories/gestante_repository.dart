import 'package:gestcrm/data/datasources/gestante_datasource.dart';
import 'package:gestcrm/data/models/gestante.dart';
import 'package:gestcrm/domain/repositories/gestante_repository_interface.dart';

class GestanteRepository implements IGestanteRepository {
  final GestanteDatasource _datasource;

  GestanteRepository(this._datasource);

  @override
  Future<void> save(Gestante gestante) => _datasource.saveGestante(gestante);

  @override
  Future<List<Gestante>> getAll() => _datasource.getAllGestantes();

  @override
  Future<Gestante?> getById(String id) => _datasource.getGestanteById(id);

  @override
  Future<void> delete(String id) => _datasource.softDeleteGestante(id);

  @override
  Future<List<Gestante>> getByStatus(StatusLead status) => _datasource.getByStatus(status);

  @override
  Future<List<Gestante>> search(String query) => _datasource.searchGestantes(query);

  @override
  Future<int> countByStatus(StatusLead status) => _datasource.countByStatus(status);

  @override
  Future<int> getTotalRevenue(DateTime start, DateTime end) => _datasource.getTotalRevenue(start, end);

  @override
  Future<void> clearAll() => _datasource.clearAllData();

  Future<Object?> buscarPorId(String s) async {}
}
