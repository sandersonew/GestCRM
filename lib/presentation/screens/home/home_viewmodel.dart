import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestcrm/domain/entities/gestante_entity.dart';
import 'package:gestcrm/presentation/providers/gestantes_provider.dart';

class HomeViewModel {
  final Ref _ref;

  HomeViewModel(this._ref);

  AsyncValue<List<Gestante>> get gestantes => _ref.watch(gestantesNotifierProvider);

  void recarregar() {
    _ref.read(gestantesNotifierProvider.notifier).carregar();
  }
}

final homeViewModelProvider = Provider((ref) => HomeViewModel(ref));
