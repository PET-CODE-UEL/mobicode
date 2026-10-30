import 'package:flutter/material.dart';

import '../tema.dart';

// Espelham as tabelas de database/script_banco.sql, só com o que as telas usam.

enum TipoCartao {
  integral('Integral', 6.50),
  estudante('Estudante', 3.25);

  const TipoCartao(this.rotulo, this.tarifa);

  final String rotulo;

  /// Tarifa vigente em reais (tabela `tarifa`).
  final double tarifa;
}

class Cartao {
  Cartao({required this.numero, required this.tipo, required this.saldoReais, this.isencao});

  final String numero;
  final TipoCartao tipo;
  double saldoReais;

  /// 'INTEGRAL' ou 'PARCIAL', só no cartão de estudante.
  final String? isencao;

  /// Como a view vw_creditos_cartao: piso(saldo / tarifa vigente).
  int get creditos => (saldoReais / tipo.tarifa + 1e-9).floor();
}

class Movimento {
  const Movimento({required this.data, required this.tipo, required this.creditos, required this.valor});

  final DateTime data;
  final TipoCartao tipo;
  final int creditos;
  final double valor;
}

class Ponto {
  const Ponto({required this.id, required this.nome, required this.distanciaM});

  final int id;
  final String nome;

  /// Distância simulada até o usuário.
  final int distanciaM;
}

class Parada {
  const Parada(this.pontoId, this.minutosDoInicio);

  final int pontoId;
  final int minutosDoInicio;
}

class Sentido {
  const Sentido(this.descricao, this.paradas);

  final String descricao;
  final List<Parada> paradas;
}

class Linha {
  const Linha({
    required this.codigo,
    required this.nome,
    required this.sentidos,
    Color? cor,
    this.intervaloMin = 15,
    this.defasagemMin = 0,
  }) : _cor = cor;

  final String codigo;
  final String nome;
  final List<Sentido> sentidos;
  final Color? _cor;
  Color get cor => _cor ?? Cores.teal;

  /// Partidas a cada [intervaloMin] minutos, começando em [defasagemMin] depois da hora cheia.
  final int intervaloMin;
  final int defasagemMin;
}

enum RotuloLocal { casa, trabalho, favorito }

class LocalSalvo {
  const LocalSalvo({required this.rotulo, required this.nome, required this.endereco, this.minutos = 30});

  final RotuloLocal rotulo;
  final String nome;
  final String endereco;

  /// Tempo estimado de viagem até lá, mostrado na busca de rota.
  final int minutos;

  LocalSalvo copiar({String? nome, String? endereco}) =>
      LocalSalvo(rotulo: rotulo, nome: nome ?? this.nome, endereco: endereco ?? this.endereco, minutos: minutos);
}

enum AvatarMapa { seta, mascote }

enum BlocoHome {
  cartao('Cartão Transporte'),
  linhas('Linhas Salvas'),
  pontos('Pontos Salvos');

  const BlocoHome(this.rotulo);

  final String rotulo;
}

/// Um trecho de uma rota calculada (tabela perna_trajeto).
sealed class Trecho {
  const Trecho(this.minutos);

  final int minutos;
}

class Caminhada extends Trecho {
  const Caminhada({required int minutos, required this.metros, required this.ate}) : super(minutos);

  final int metros;
  final String ate;
}

class Onibus extends Trecho {
  const Onibus({
    required int minutos,
    required this.linha,
    required this.sentido,
    required this.paradas,
    required this.desembarque,
    required this.chegadas,
  }) : super(minutos);

  final String linha;
  final String sentido;

  /// Paradas entre o embarque e o desembarque.
  final List<String> paradas;
  final String desembarque;
  final List<String> chegadas;
}

class Baldeacao extends Trecho {
  const Baldeacao() : super(0);
}

class Rota {
  const Rota(this.trechos);

  final List<Trecho> trechos;

  int get minutos => trechos.fold(0, (soma, t) => soma + t.minutos);
  List<Onibus> get onibus => trechos.whereType<Onibus>().toList();
}

/// Dados pessoais que o backend guarda mas ainda não devolve (só nome, email e celular vêm da API).
class Perfil {
  const Perfil({
    required this.nomeCompleto,
    required this.email,
    required this.celular,
    this.cpf = '',
    this.rg = '',
    this.nascimento,
    this.cep = '',
    this.endereco = '',
  });

  final String nomeCompleto;
  final String email;
  final String celular;
  final String cpf;
  final String rg;
  final DateTime? nascimento;
  final String cep;
  final String endereco;

  String get primeiroNome => nomeCompleto.trim().split(RegExp(r'\s+')).first;

  bool get menorDeIdade => nascimento != null && idade(nascimento!) < 18;

  Perfil copiar({
    String? nomeCompleto,
    String? celular,
    String? cpf,
    String? rg,
    DateTime? nascimento,
    String? cep,
    String? endereco,
  }) =>
      Perfil(
        nomeCompleto: nomeCompleto ?? this.nomeCompleto,
        email: email,
        celular: celular ?? this.celular,
        cpf: cpf ?? this.cpf,
        rg: rg ?? this.rg,
        nascimento: nascimento ?? this.nascimento,
        cep: cep ?? this.cep,
        endereco: endereco ?? this.endereco,
      );
}

/// Tabela responsavel: obrigatório para menor de 18.
class Responsavel {
  const Responsavel({
    required this.nomeCompleto,
    required this.cpf,
    required this.nascimento,
    required this.telefone,
    this.rg = '',
    this.email = '',
  });

  final String nomeCompleto;
  final String cpf;
  final String rg;
  final DateTime nascimento;
  final String telefone;
  final String email;
}

enum Isencao {
  integral('Integral - 100%'),
  parcial('Parcial - 50%');

  const Isencao(this.rotulo);

  final String rotulo;
}

/// Tabela solicitacao_passe, só o que o formulário preenche.
class SolicitacaoPasse {
  const SolicitacaoPasse({
    required this.renovacao,
    required this.instituicao,
    required this.isencao,
    required this.linhas,
  });

  final bool renovacao;
  final String instituicao;
  final Isencao isencao;
  final List<String> linhas;
}

int idade(DateTime nascimento, [DateTime? hoje]) {
  final h = hoje ?? DateTime.now();
  var anos = h.year - nascimento.year;
  if (h.month < nascimento.month || (h.month == nascimento.month && h.day < nascimento.day)) anos--;
  return anos;
}
