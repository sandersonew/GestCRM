import 'package:gestcrm/domain/entities/gestante_entity.dart';
import 'package:gestcrm/domain/repositories/gestante_repository_interface.dart';

class GetAllGestantes {
  final IGestanteRepository _repository;

  GetAllGestantes(this._repository);

  Future<List<Gestante>> call() async {
    return await _repository.getAll();
  }
}
