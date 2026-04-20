import 'package:gestcrm/domain/repositories/gestante_repository_interface.dart';

class DeleteGestante {
  final IGestanteRepository _repository;

  DeleteGestante(this._repository);

  Future<void> call(String id) async {
    return await _repository.delete(id);
  }
}
