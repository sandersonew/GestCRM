import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestcrm/domain/entities/gestante_entity.dart';
import 'package:gestcrm/presentation/providers/gestantes_provider.dart';
import 'package:uuid/uuid.dart';

class GestanteFormViewModel extends StateNotifier<Gestante?> {
  final Ref _ref;
  final String? gestanteId;

  GestanteFormViewModel(this._ref, this.gestanteId) : super(null) {
    if (gestanteId != null) {
      _loadGestante();
    }
  }

  void _loadGestante() {
    // Busca no repositório ou no estado atual da lista
    final gestantes = _ref.read(gestantesNotifierProvider).value ?? [];
    try {
      final gestante = gestantes.firstWhere((g) => g.id == gestanteId);
      state = gestante;
    } catch (_) {
      // Caso não encontre na lista (ex: recarregamento de página), 
      // poderíamos buscar direto no banco, mas por enquanto mantemos nulo
      state = null;
    }
  }

  Future<void> save({
    required String nome,
    required String telefone,
    String? cidade,
    String? uf,
    String? pais,
    DateTime? dpp,
    String? origemLead,
    int? valorOrcamentoCentavos,
    String? observacoes,
    StatusLead? status,
  }) async {
    final now = DateTime.now();
    
    // Lógica de fechamento:
    DateTime? dataFechamento = state?.dataFechamento;
    int? valorFechado = state?.valorFechadoCentavos;

    if (status == StatusLead.fechado) {
      if (state?.status != StatusLead.fechado) {
        dataFechamento = now;
      }
      // 🔥 AQUI ESTÁ A CHAVE: Sincroniza os dois campos de valor
      valorFechado = valorOrcamentoCentavos;
    } else {
      dataFechamento = null;
      valorFechado = null;
    }

    final gestante = state?.copyWith(
      nome: nome,
      telefone: telefone,
      cidade: cidade,
      uf: uf,
      pais: pais,
      dpp: dpp,
      origemLead: origemLead,
      valorOrcamentoCentavos: valorOrcamentoCentavos, // Este é o valor da ficha
      valorFechadoCentavos: valorFechado,          // Este é o valor da receita
      dataFechamento: dataFechamento,
      observacoes: observacoes,
      status: status,
      updatedAt: now,
    ) ?? Gestante(
      id: const Uuid().v4(),
      nome: nome,
      telefone: telefone,
      dataContato: now,
      status: status ?? StatusLead.novo,
      prioridade: Prioridade.media,
      createdAt: now,
      updatedAt: now,
      cidade: cidade,
      uf: uf,
      pais: pais,
      dpp: dpp,
      origemLead: origemLead,
      valorOrcamentoCentavos: valorOrcamentoCentavos,
      valorFechadoCentavos: valorFechado,
      dataFechamento: dataFechamento,
      observacoes: observacoes,
    );

    await _ref.read(gestantesNotifierProvider.notifier).adicionarOuAtualizar(gestante);
    
    // 🔥 CORREÇÃO: Atualiza o estado interno imediatamente após salvar
    state = gestante;
  }
}

// 🔥 CORREÇÃO: Adicionado .autoDispose para limpar a memória ao fechar a tela
final gestanteFormViewModelProvider = StateNotifierProvider.autoDispose.family<GestanteFormViewModel, Gestante?, String?>((ref, id) {
  return GestanteFormViewModel(ref, id);
});
