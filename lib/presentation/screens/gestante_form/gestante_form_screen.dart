import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestcrm/core/utils/currency_formatter.dart';
import 'package:gestcrm/core/utils/date_utils.dart';
import 'package:gestcrm/core/utils/phone_validator.dart';
import 'package:gestcrm/domain/entities/gestante_entity.dart';
import 'package:gestcrm/presentation/screens/gestante_form/gestante_form_viewmodel.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class GestanteFormScreen extends ConsumerStatefulWidget {
  final String? id;
  const GestanteFormScreen({super.key, this.id});

  @override
  ConsumerState<GestanteFormScreen> createState() => _GestanteFormScreenState();
}

class _GestanteFormScreenState extends ConsumerState<GestanteFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nomeController;
  late TextEditingController _telefoneController;
  late TextEditingController _cidadeController;
  late TextEditingController _paisController;
  late TextEditingController _valorController;
  late TextEditingController _obsController;

  String? _uf;
  DateTime? _dpp;
  String? _origem;
  StatusLead _status = StatusLead.novo;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController();
    _telefoneController = TextEditingController();
    _cidadeController = TextEditingController();
    _paisController = TextEditingController();
    _valorController = TextEditingController();
    _obsController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final gestante = ref.read(gestanteFormViewModelProvider(widget.id));
      if (gestante != null) {
        setState(() {
          _nomeController.text = gestante.nome;
          _telefoneController.text = gestante.telefone;
          _cidadeController.text = gestante.cidade ?? '';
          _paisController.text = gestante.pais ?? '';

          // 🔥 CORREÇÃO 1: Prioriza o valorFechadoCentavos se o status for FECHADO
          final valorParaExibir = (gestante.status == StatusLead.fechado)
              ? gestante.valorFechadoCentavos
              : gestante.valorOrcamentoCentavos;

          _valorController.text = valorParaExibir != null
              ? (valorParaExibir / 100).toStringAsFixed(2).replaceAll('.', ',')
              : '';

          _obsController.text = gestante.observacoes ?? '';
          _uf = gestante.uf;
          _dpp = gestante.dpp;
          _origem = gestante.origemLead;
          _status = gestante.status;
        });
      }
    });
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _telefoneController.dispose();
    _cidadeController.dispose();
    _paisController.dispose();
    _valorController.dispose();
    _obsController.dispose();
    super.dispose();
  }

  Future<void> _salvar({bool abrirWhats = false}) async {
    if (_formKey.currentState!.validate()) {
      // Pega o valor atual do controller ANTES de salvar
      final valorDigitado = CurrencyFormatter.parseToCentavos(_valorController.text);

      await ref.read(gestanteFormViewModelProvider(widget.id).notifier).save(
        nome: _nomeController.text,
        telefone: _telefoneController.text,
        cidade: _cidadeController.text,
        pais: _paisController.text,
        uf: _uf,
        dpp: _dpp,
        origemLead: _origem,
        valorOrcamentoCentavos: valorDigitado,
        observacoes: _obsController.text,
        status: _status,
      );

      if (!mounted) return;

      // 🔥 CORREÇÃO: Mostra mensagem de sucesso por 2.5 segundos
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dados salvos com sucesso!'),
          duration: Duration(milliseconds: 2500),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      if (abrirWhats) {
        await _abrirWhatsApp(_telefoneController.text);
      }

      // 🔥 CORREÇÃO: Aguarda os 2.5 segundos exatos antes de mudar de página
      await Future.delayed(const Duration(milliseconds: 1000));

      if (mounted) {
        // Força a navegação para a lista de gestantes (ou página inicial)
        context.go('/gestantes');
      }
    }
  }

  Future<void> _abrirWhatsApp(String telefone) async {
    // Remove tudo que não é número
    var numero = telefone.replaceAll(RegExp(r'\D'), '');
    
    // Se o número não começar com 55 e tiver 10 ou 11 dígitos (padrão Brasil), adiciona o 55
    if (!numero.startsWith('55') && (numero.length == 10 || numero.length == 11)) {
      numero = '55$numero';
    }
    
    final url = Uri.parse('https://wa.me/$numero');

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível abrir o WhatsApp')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.id == null ? 'Nova Gestante' : 'Editar Gestante'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Obrigatório' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telefoneController,
                decoration: const InputDecoration(
                  labelText: 'Telefone *',
                  hintText: '(11) 99999-9999',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: PhoneValidator.validate,
              ),
              const SizedBox(height: 16),

              // 🔥 LINHA CORRIGIDA (SEM OVERFLOW)
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _cidadeController,
                      decoration: const InputDecoration(
                        labelText: 'Cidade',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2, // 🔥 mais espaço para UF
                    child: DropdownButtonFormField<String>(
                      value: _uf,
                      isExpanded: true, // 🔥 resolve overflow
                      decoration: const InputDecoration(
                        labelText: 'UF',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        "AC","AL","AP","AM","BA","CE","DF","ES","GO","MA",
                        "MT","MS","MG","PA","PB","PR","PE","PI","RJ","RN",
                        "RS","RO","RR","SC","SP","SE","TO"
                      ]
                          .map((uf) =>
                          DropdownMenuItem(value: uf, child: Text(uf)))
                          .toList(),
                      onChanged: (v) => setState(() => _uf = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _paisController,
                      decoration: const InputDecoration(
                        labelText: 'País',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate:
                    _dpp ?? DateTime.now().add(const Duration(days: 280)),
                    firstDate:
                    DateTime.now().subtract(const Duration(days: 300)),
                    lastDate:
                    DateTime.now().add(const Duration(days: 400)),
                  );
                  if (picked != null) setState(() => _dpp = picked);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Data Provável do Parto',
                    suffixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(_dpp == null
                      ? 'Selecione uma data'
                      : AppDateUtils.format(_dpp)),
                ),
              ),

              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _origem,
                decoration: const InputDecoration(
                  labelText: 'Origem',
                  border: OutlineInputBorder(),
                ),
                items: ["Instagram", "Facebook", "Indicação", "Google", "Outro"]
                    .map((o) =>
                    DropdownMenuItem(value: o, child: Text(o)))
                    .toList(),
                onChanged: (v) => setState(() => _origem = v),
              ),

              const SizedBox(height: 16),
              DropdownButtonFormField<StatusLead>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: StatusLead.values
                    .map((s) =>
                    DropdownMenuItem(value: s, child: Text(s.label)))
                    .toList(),
                onChanged: (v) => setState(() => _status = v!),
              ),

              const SizedBox(height: 16),
              TextFormField(
                controller: _valorController,
                decoration: const InputDecoration(
                  labelText: 'Valor do Orçamento',
                  prefixText: 'R\$ ',
                  border: OutlineInputBorder(),
                  hintText: '0,00',
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (_status == StatusLead.orcamentoEnviado ||
                      _status == StatusLead.aguardandoResposta) {
                    if (v == null || v.isEmpty || v == '0,00') {
                      return 'Valor obrigatório para este status';
                    }
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),
              TextFormField(
                controller: _obsController,
                decoration: const InputDecoration(
                  labelText: 'Observações',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _salvar(),
                      child: const Text('Salvar'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                  onPressed: () => _salvar(abrirWhats: true),
                  child: const Text('Salvar e chamar no WhatsApp'),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}