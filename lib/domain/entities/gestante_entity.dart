import 'package:flutter/material.dart';

enum StatusLead {
  novo('Novo', 1, Colors.blue),
  emAtendimento('Em atendimento', 2, Colors.orange),
  orcamentoEnviado('Orçamento enviado', 3, Colors.amber),
  aguardandoResposta('Aguardando resposta', 4, Colors.deepPurple),
  fechado('Fechado', 5, Colors.green),
  perdido('Perdido', 6, Colors.red);

  final String label;
  final int ordem;
  final Color cor;
  const StatusLead(this.label, this.ordem, this.cor);

  static StatusLead fromString(String value) {
    return StatusLead.values.firstWhere((e) => e.name == value, orElse: () => StatusLead.novo);
  }
}

enum Prioridade {
  alta('Alta', 1, Colors.red),
  media('Média', 2, Colors.orange),
  baixa('Baixa', 3, Colors.green);

  final String label;
  final int valor;
  final Color cor;
  const Prioridade(this.label, this.valor, this.cor);

  static Prioridade fromInt(int value) {
    return Prioridade.values.firstWhere((e) => e.valor == value, orElse: () => Prioridade.media);
  }
}

class Gestante {
  final String id;
  final String nome;
  final String telefone;
  final DateTime dataContato;
  final StatusLead status;
  final Prioridade prioridade;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  final String? cidade;
  final String? uf;
  final String? pais;
  final DateTime? dpp;
  final String? origemLead;
  final int? valorOrcamentoCentavos;
  final int? valorFechadoCentavos;
  final DateTime? dataOrcamento;
  final DateTime? dataFechamento;
  final String? descricaoPacote;
  final String? motivoPerdido;
  final DateTime? dataParaRetorno;
  final String? observacoes;
  final DateTime? deletedAt;

  Gestante({
    required this.id,
    required this.nome,
    required this.telefone,
    required this.dataContato,
    required this.status,
    required this.prioridade,
    required this.createdAt,
    required this.updatedAt,
    this.cidade,
    this.uf,
    this.pais,
    this.dpp,
    this.origemLead,
    this.valorOrcamentoCentavos,
    this.valorFechadoCentavos,
    this.dataOrcamento,
    this.dataFechamento,
    this.descricaoPacote,
    this.motivoPerdido,
    this.dataParaRetorno,
    this.observacoes,
    this.deletedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'telefone': telefone,
      'dataContato': dataContato.millisecondsSinceEpoch,
      'status': status.name,
      'prioridade': prioridade.valor,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
      'cidade': cidade,
      'uf': uf,
      'pais': pais,
      'dpp': dpp?.millisecondsSinceEpoch,
      'origemLead': origemLead,
      'valorOrcamentoCentavos': valorOrcamentoCentavos,
      'valorFechadoCentavos': valorFechadoCentavos,
      'dataOrcamento': dataOrcamento?.millisecondsSinceEpoch,
      'dataFechamento': dataFechamento?.millisecondsSinceEpoch,
      'descricaoPacote': descricaoPacote,
      'motivoPerdido': motivoPerdido,
      'dataParaRetorno': dataParaRetorno?.millisecondsSinceEpoch,
      'observacoes': observacoes,
      'deletedAt': deletedAt?.millisecondsSinceEpoch,
    };
  }

  factory Gestante.fromMap(Map<String, dynamic> map) {
    return Gestante(
      id: map['id'],
      nome: map['nome'],
      telefone: map['telefone'],
      dataContato: DateTime.fromMillisecondsSinceEpoch(map['dataContato']),
      status: StatusLead.fromString(map['status']),
      prioridade: Prioridade.fromInt(map['prioridade']),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt']),
      cidade: map['cidade'],
      uf: map['uf'],
      pais: map['pais'],
      dpp: map['dpp'] != null ? DateTime.fromMillisecondsSinceEpoch(map['dpp']) : null,
      origemLead: map['origemLead'],
      valorOrcamentoCentavos: map['valorOrcamentoCentavos'],
      valorFechadoCentavos: map['valorFechadoCentavos'],
      dataOrcamento: map['dataOrcamento'] != null ? DateTime.fromMillisecondsSinceEpoch(map['dataOrcamento']) : null,
      dataFechamento: map['dataFechamento'] != null ? DateTime.fromMillisecondsSinceEpoch(map['dataFechamento']) : null,
      descricaoPacote: map['descricaoPacote'],
      motivoPerdido: map['motivoPerdido'],
      dataParaRetorno: map['dataParaRetorno'] != null ? DateTime.fromMillisecondsSinceEpoch(map['dataParaRetorno']) : null,
      observacoes: map['observacoes'],
      deletedAt: map['deletedAt'] != null ? DateTime.fromMillisecondsSinceEpoch(map['deletedAt']) : null,
    );
  }

  Gestante copyWith({
    String? nome,
    String? telefone,
    DateTime? dataContato,
    StatusLead? status,
    Prioridade? prioridade,
    DateTime? updatedAt,
    String? cidade,
    String? uf,
    String? pais,
    DateTime? dpp,
    String? origemLead,
    int? valorOrcamentoCentavos,
    int? valorFechadoCentavos,
    DateTime? dataOrcamento,
    DateTime? dataFechamento,
    String? descricaoPacote,
    String? motivoPerdido,
    DateTime? dataParaRetorno,
    String? observacoes,
    DateTime? deletedAt,
  }) {
    return Gestante(
      id: this.id,
      nome: nome ?? this.nome,
      telefone: telefone ?? this.telefone,
      dataContato: dataContato ?? this.dataContato,
      status: status ?? this.status,
      prioridade: prioridade ?? this.prioridade,
      createdAt: this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      cidade: cidade ?? this.cidade,
      uf: uf ?? this.uf,
      pais: pais ?? this.pais,
      dpp: dpp ?? this.dpp,
      origemLead: origemLead ?? this.origemLead,
      valorOrcamentoCentavos: valorOrcamentoCentavos ?? this.valorOrcamentoCentavos,
      valorFechadoCentavos: valorFechadoCentavos ?? this.valorFechadoCentavos,
      dataOrcamento: dataOrcamento ?? this.dataOrcamento,
      dataFechamento: dataFechamento ?? this.dataFechamento,
      descricaoPacote: descricaoPacote ?? this.descricaoPacote,
      motivoPerdido: motivoPerdido ?? this.motivoPerdido,
      dataParaRetorno: dataParaRetorno ?? this.dataParaRetorno,
      observacoes: observacoes ?? this.observacoes,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
