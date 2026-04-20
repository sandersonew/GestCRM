import 'dart:convert';
import 'package:gestcrm/domain/entities/gestante_entity.dart';
import 'package:gestcrm/domain/repositories/gestante_repository_interface.dart';

class ImportData {
  final IGestanteRepository _repository;

  ImportData(this._repository);

  Future<void> call(String jsonString) async {
    final List<dynamic> list = jsonDecode(jsonString);
    for (var item in list) {
      final gestante = Gestante.fromMap(item);
      await _repository.save(gestante);
    }
  }
}
