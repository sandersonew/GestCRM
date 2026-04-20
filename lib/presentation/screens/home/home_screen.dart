import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestcrm/core/utils/currency_formatter.dart';
import 'package:gestcrm/presentation/providers/metrics_provider.dart';
import 'package:gestcrm/presentation/providers/gestantes_provider.dart';
import 'package:gestcrm/presentation/widgets/gestante_list_tile.dart';
import 'package:gestcrm/presentation/widgets/metric_card.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(metricsProvider);
    final gestantesAsync = ref.watch(gestantesNotifierProvider);
    final selectedMonth = ref.watch(selectedMonthProvider);
    final selectedYear = ref.watch(selectedYearProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.png',
              height: 32,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.pregnant_woman),
            ),
            const SizedBox(width: 10),
            const Text('GestCRM'),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Resumo',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                _MonthPicker(
                  selectedMonth: selectedMonth,
                  selectedYear: selectedYear,
                  onChanged: (month, year) {
                    ref.read(selectedMonthProvider.notifier).state = month;
                    ref.read(selectedYearProvider.notifier).state = year;
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            metricsAsync.when(
              data: (metrics) => Column(
                children: [
                  Row(
                    children: [
                      MetricCard(
                        title: 'Total',
                        value: metrics.total.toString(),
                        icon: Icons.people,
                        color: Colors.blue,
                      ),
                      MetricCard(
                        title: 'Novos (Hoje)',
                        value: metrics.novosHoje.toString(),
                        icon: Icons.fiber_new,
                        color: Colors.green,
                      ),
                      MetricCard(
                        title: 'Fechados (Mês)',
                        value: metrics.fechadosMes.toString(),
                        icon: Icons.check_circle,
                        color: Colors.purple,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          const Icon(Icons.attach_money, color: Colors.green, size: 40),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Receita Mensal (${DateFormat('MMMM', 'pt_BR').format(DateTime(selectedYear, selectedMonth))})'),
                              Text(
                                CurrencyFormatter.formatCentavos(metrics.receitaMes),
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Erro ao carregar métricas: $err'),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recentes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () => context.go('/gestantes'),
                  child: const Text('Ver todas'),
                ),
              ],
            ),
            gestantesAsync.when(
              data: (gestantes) {
                final recentes = gestantes.take(5).toList();
                if (recentes.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text('Nenhuma gestante cadastrada.')),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recentes.length,
                  itemBuilder: (context, index) {
                    final gestante = recentes[index];
                    return GestanteListTile(
                      gestante: gestante,
                      onTap: () => context.push('/gestante/${gestante.id}'),
                      onWhatsApp: () => _abrirWhatsApp(gestante.telefone),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Erro: $err'),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/novo'),
        label: const Text('Nova Gestante'),
        icon: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) context.go('/gestantes');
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

class _MonthPicker extends StatelessWidget {
  final int selectedMonth;
  final int selectedYear;
  final Function(int, int) onChanged;

  const _MonthPicker({
    required this.selectedMonth,
    required this.selectedYear,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime(selectedYear, selectedMonth),
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
          initialDatePickerMode: DatePickerMode.year,
        );
        if (picked != null) {
          onChanged(picked.month, picked.year);
        }
      },
      icon: const Icon(Icons.calendar_month),
      label: Text(
        DateFormat('MMM/yy', 'pt_BR').format(DateTime(selectedYear, selectedMonth)),
      ),
    );
  }
}
