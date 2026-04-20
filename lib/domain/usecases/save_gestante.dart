import 'package:gestcrm/domain/entities/gestante_entity.dart';
import 'package:gestcrm/domain/repositories/gestante_repository_interface.dart';

class SaveGestante {
  final IGestanteRepository _repository;

  SaveGestante(this._repository);

  Future<void> call(Gestante gestante) async {
    return await _repository.save(gestante);
  }
}
