import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestcrm/domain/entities/gestante_entity.dart';
import 'package:gestcrm/presentation/providers/gestantes_provider.dart';

class GestantesListViewModel extends StateNotifier<AsyncValue<List<Gestante>>> {
  final Ref _ref;
  String _searchTerm = '';
  StatusLead? _statusFilter;

  GestantesListViewModel(this._ref) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    // Escuta as mudanças no provedor principal e aplica filtros locais
    _ref.listen(gestantesNotifierProvider, (previous, next) {
      _applyFilters();
    }, fireImmediately: true);

    // Escuta as mudanças nos filtros externos (UI)
    _ref.listen(statusFilterProvider, (previous, next) {
      _statusFilter = next;
      _applyFilters();
    });
  }

  void setSearchTerm(String term) {
    _searchTerm = term;
    _applyFilters();
  }

  void setStatusFilter(StatusLead? status) {
    _statusFilter = status;
    _applyFilters();
  }

  void _applyFilters() {
    final allGestantesAsync = _ref.read(gestantesNotifierProvider);
    
    allGestantesAsync.when(
      data: (gestantes) {
        var filtered = gestantes;
        
        if (_statusFilter != null) {
          filtered = filtered.where((g) => g.status == _statusFilter).toList();
        }
        
        if (_searchTerm.isNotEmpty) {
          final term = _searchTerm.toLowerCase();
          filtered = filtered.where((g) => 
            g.nome.toLowerCase().contains(term) || 
            g.telefone.contains(term)
          ).toList();
        }
        
        state = AsyncValue.data(filtered);
      },
      loading: () => state = const AsyncValue.loading(),
      error: (err, stack) => state = AsyncValue.error(err, stack),
    );
  }

  Future<void> deletar(String id) async {
    await _ref.read(gestantesNotifierProvider.notifier).deletar(id);
  }
}

final gestantesListViewModelProvider = StateNotifierProvider<GestantesListViewModel, AsyncValue<List<Gestante>>>((ref) {
  return GestantesListViewModel(ref);
});

final searchTermProvider = StateProvider<String>((ref) => '');
final statusFilterProvider = StateProvider<StatusLead?>((ref) => null);
