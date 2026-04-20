import 'package:gestcrm/data/models/gestante.dart';

abstract class IGestanteRepository {
  Future<void> save(Gestante gestante);
  Future<List<Gestante>> getAll();
  Future<Gestante?> getById(String id);
  Future<void> delete(String id);
  Future<List<Gestante>> getByStatus(StatusLead status);
  Future<List<Gestante>> search(String query);
  Future<int> countByStatus(StatusLead status);
  Future<int> getTotalRevenue(DateTime start, DateTime end);
  Future<void> clearAll();
}
