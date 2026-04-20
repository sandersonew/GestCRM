import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestcrm/domain/entities/gestante_entity.dart';
import 'package:gestcrm/presentation/screens/gestantes_list/gestantes_list_viewmodel.dart';
import 'package:gestcrm/presentation/widgets/confirm_dialog.dart';
import 'package:gestcrm/presentation/widgets/empty_state.dart';
import 'package:gestcrm/presentation/widgets/gestante_list_tile.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class GestantesListScreen extends ConsumerWidget {
  const GestantesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gestantesAsync = ref.watch(gestantesListViewModelProvider);
    final currentStatus = ref.watch(statusFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestantes'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: (val) => ref.read(gestantesListViewModelProvider.notifier).setSearchTerm(val),
              decoration: InputDecoration(
                hintText: 'Buscar por nome ou telefone...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Todos'),
                  selected: currentStatus == null,
                  onSelected: (_) => ref.read(statusFilterProvider.notifier).state = null,
                ),
                ...StatusLead.values.map((status) => Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: FilterChip(
                    label: Text(status.label),
                    selected: currentStatus == status,
                    onSelected: (_) => ref.read(statusFilterProvider.notifier).state = status,
                  ),
                )),
              ],
            ),
          ),
          Expanded(
            child: gestantesAsync.when(
              data: (gestantes) {
                if (gestantes.isEmpty) return const EmptyState();
                
                return ListView.builder(
                  itemCount: gestantes.length,
                  itemBuilder: (context, index) {
                    final gestante = gestantes[index];
                    return Dismissible(
                      key: Key(gestante.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        color: Colors.red,
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (dir) => ConfirmDialog.show(
                        context,
                        content: 'Deseja excluir ${gestante.nome}?',
                      ),
                      onDismissed: (_) {
                        ref.read(gestantesListViewModelProvider.notifier).deletar(gestante.id);
                      },
                      child: GestanteListTile(
                        gestante: gestante,
                        onTap: () => context.push('/gestante/${gestante.id}'),
                        onWhatsApp: () => _abrirWhatsApp(gestante.telefone),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Erro: $err')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/novo'),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) context.go('/');
          if (index == 2) context.go('/config');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Início'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Gestantes'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Config'),
        ],
      ),
    );
  }

  void _abrirWhatsApp(String telefone) async {
    final numero = telefone.replaceAll(RegExp(r'\D'), '');
    final url = Uri.parse('https://wa.me/55$numero');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Não foi possível abrir o WhatsApp');
    }
  }
}
