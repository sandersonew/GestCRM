import 'dart:convert';
import 'package:gestcrm/domain/repositories/gestante_repository_interface.dart';

class ExportData {
  final IGestanteRepository _repository;

  ExportData(this._repository);

  Future<String> call() async {
    final gestantes = await _repository.getAll();
    final data = gestantes.map((g) => g.toMap()).toList();
    return jsonEncode(data);
  }
}
