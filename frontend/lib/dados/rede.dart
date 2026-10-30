import 'package:flutter/material.dart';

import '../tema.dart';
import 'modelos.dart';

// Rede de transporte simulada. No banco ela vem de seed SQL (linha, sentido, ponto,
// sentido_ponto, horario); enquanto não houver endpoint, as telas leem daqui.

const pontos = <Ponto>[
  Ponto(id: 1, nome: 'Rua Mato Grosso, 105', distanciaM: 250),
  Ponto(id: 2, nome: 'Rua Goiás, 106', distanciaM: 400),
  Ponto(id: 3, nome: 'Rua Sergipe, 107', distanciaM: 520),
  Ponto(id: 4, nome: 'Rua Tocantins, 108', distanciaM: 700),
  Ponto(id: 5, nome: 'Avenida Brasil, 109', distanciaM: 900),
  Ponto(id: 6, nome: 'Terminal Central', distanciaM: 2800),
  Ponto(id: 7, nome: 'Biblioteca Municipal', distanciaM: 2500),
  Ponto(id: 8, nome: 'Rua das Azaleias, 111', distanciaM: 80),
  Ponto(id: 9, nome: 'Rua Piauí, 104', distanciaM: 350),
  Ponto(id: 10, nome: 'Rua Uruguai, 625', distanciaM: 3100),
  Ponto(id: 11, nome: 'Rua Amapá, 757', distanciaM: 4200),
  Ponto(id: 12, nome: 'Rua das Orquídeas, 1979', distanciaM: 600),
  Ponto(id: 13, nome: 'Alameda dos Ipês, 321', distanciaM: 950),
  Ponto(id: 14, nome: 'Avenida Brasil, 1202', distanciaM: 1300),
  Ponto(id: 15, nome: 'Avenida Brasil, 1498', distanciaM: 1500),
  Ponto(id: 16, nome: 'Avenida Brasil, 1657', distanciaM: 1700),
  Ponto(id: 17, nome: 'Rua Lavras do Sutil, 308', distanciaM: 1900),
  Ponto(id: 18, nome: 'Rua Estevão Pereira, 15', distanciaM: 2100),
  Ponto(id: 19, nome: 'Praça Maria Taquara', distanciaM: 2300),
  Ponto(id: 20, nome: 'Rua dos Professores, 830', distanciaM: 2500),
  Ponto(id: 21, nome: 'Rua João Ubaldo Ribeiro, 73', distanciaM: 2700),
  Ponto(id: 22, nome: 'E.M.E.B. Prof. João Rafael Carvalho', distanciaM: 2900),
  Ponto(id: 23, nome: 'Universidade', distanciaM: 7800),
  Ponto(id: 24, nome: 'Centro de Eventos', distanciaM: 5200),
  Ponto(id: 25, nome: 'Jardim Santa Marta', distanciaM: 1800),
  Ponto(id: 26, nome: 'Guaporé', distanciaM: 4600),
  Ponto(id: 27, nome: 'São Matheus', distanciaM: 6100),
  Ponto(id: 28, nome: 'Belvedere', distanciaM: 5400),
  Ponto(id: 29, nome: 'Recanto dos Sabiás', distanciaM: 6900),
  Ponto(id: 30, nome: 'Santo Amaro', distanciaM: 5800),
  Ponto(id: 31, nome: 'Vila Helena', distanciaM: 3900),
  Ponto(id: 32, nome: 'Cafezal', distanciaM: 7200),
  Ponto(id: 33, nome: 'Ernani Moura Lima', distanciaM: 6400),
  Ponto(id: 34, nome: 'Distrito Industrial', distanciaM: 9800),
  Ponto(id: 35, nome: 'Parque das Indústrias', distanciaM: 8700),
];

/// Ida pela lista dada e volta pela lista invertida, com os mesmos intervalos.
List<Sentido> _idaEVolta(String ida, String volta, List<Parada> paradas) {
  final total = paradas.last.minutosDoInicio;
  return [
    Sentido(ida, paradas),
    Sentido(volta, [for (final p in paradas.reversed) Parada(p.pontoId, total - p.minutosDoInicio)]),
  ];
}

final linhas = <Linha>[
  Linha(
    codigo: '123',
    nome: 'Jardim Santa Marta',
    defasagemMin: 7,
    intervaloMin: 10,
    sentidos: _idaEVolta('Terminal Central/Via Av. Brasil', 'Jardim Santa Marta/Via Av. Brasil', const [
      Parada(25, 0),
      Parada(8, 4),
      Parada(9, 8),
      Parada(1, 12),
      Parada(2, 15),
      Parada(3, 17),
      Parada(4, 20),
      Parada(5, 22),
      Parada(6, 25),
    ]),
  ),
  Linha(
    codigo: '305',
    nome: 'Universidade',
    defasagemMin: 3,
    sentidos: _idaEVolta('Universidade/Via Av. Brasil', 'Terminal Central/Via Av. Brasil', const [
      Parada(6, 0),
      Parada(5, 4),
      Parada(4, 6),
      Parada(7, 10),
      Parada(23, 28),
    ]),
  ),
  Linha(
    codigo: '789',
    nome: 'Terminal Central',
    defasagemMin: 5,
    intervaloMin: 10,
    sentidos: _idaEVolta('Terminal Central/Via Rua Goiás', 'Vila Helena/Via Rua Goiás', const [
      Parada(31, 0),
      Parada(8, 5),
      Parada(1, 8),
      Parada(2, 10),
      Parada(6, 18),
    ]),
  ),
  Linha(
    codigo: '147',
    nome: 'Guaporé',
    defasagemMin: 12,
    intervaloMin: 20,
    sentidos: _idaEVolta('Guaporé/Via Rua Piauí', 'Terminal Central/Via Rua Piauí', const [
      Parada(6, 0),
      Parada(7, 5),
      Parada(9, 10),
      Parada(26, 22),
    ]),
  ),
  Linha(
    codigo: '456',
    nome: 'Centro de Eventos',
    defasagemMin: 10,
    sentidos: _idaEVolta('Avenida Central', 'Rua Mato Grosso', const [
      Parada(1, 0),
      Parada(8, 3),
      Parada(12, 5),
      Parada(13, 7),
      Parada(14, 9),
      Parada(15, 11),
      Parada(16, 13),
      Parada(17, 15),
      Parada(18, 17),
      Parada(19, 19),
      Parada(20, 21),
      Parada(21, 23),
      Parada(22, 25),
      Parada(10, 27),
      Parada(24, 33),
    ]),
  ),
  Linha(
    codigo: '258',
    nome: 'São Matheus via Av. Brasil',
    defasagemMin: 2,
    intervaloMin: 30,
    sentidos: _idaEVolta('São Matheus/Via Av. Brasil', 'Biblioteca Municipal/Via Av. Brasil', const [
      Parada(7, 0),
      Parada(9, 5),
      Parada(15, 12),
      Parada(27, 25),
    ]),
  ),
  Linha(
    codigo: '565',
    nome: 'Jardim Bandeirantes',
    defasagemMin: 8,
    intervaloMin: 20,
    sentidos: _idaEVolta('Bandeirantes/Via Rua Piauí', 'Terminal Central/Via Rua Piauí', const [
      Parada(6, 0),
      Parada(8, 9),
      Parada(9, 12),
      Parada(11, 24),
    ]),
  ),
  Linha(
    codigo: '998',
    nome: 'Vila Helena',
    defasagemMin: 4,
    sentidos: _idaEVolta('Vila Helena/Via Rua Mato Grosso', 'Rua Mato Grosso', const [Parada(1, 0), Parada(31, 12)]),
  ),
  Linha(
    codigo: '1020',
    nome: 'Distrito Industrial',
    cor: Cores.laranja,
    defasagemMin: 20,
    intervaloMin: 30,
    sentidos: _idaEVolta('Distrito Industrial/Expresso', 'Terminal Central/Expresso', const [
      Parada(6, 0),
      Parada(1, 6),
      Parada(34, 30),
    ]),
  ),
  Linha(
    codigo: '624',
    nome: 'Cafezal',
    defasagemMin: 6,
    intervaloMin: 20,
    sentidos: _idaEVolta('Cafezal/Via Rua Mato Grosso', 'Terminal Central/Via Rua Mato Grosso', const [
      Parada(6, 0),
      Parada(1, 7),
      Parada(32, 26),
    ]),
  ),
  Linha(
    codigo: '759',
    nome: 'Ernani Moura Lima',
    defasagemMin: 14,
    intervaloMin: 20,
    sentidos: _idaEVolta('Ernani Moura Lima', 'Terminal Central', const [Parada(6, 0), Parada(1, 8), Parada(33, 24)]),
  ),
  Linha(
    codigo: '223',
    nome: 'Parque das Indústrias',
    defasagemMin: 9,
    intervaloMin: 30,
    sentidos: _idaEVolta('Parque das Indústrias', 'Terminal Central', const [Parada(6, 0), Parada(1, 9), Parada(35, 31)]),
  ),
  Linha(
    codigo: '101',
    nome: 'Belvedere',
    defasagemMin: 1,
    sentidos: _idaEVolta('Belvedere', 'Terminal Central', const [Parada(6, 0), Parada(5, 5), Parada(28, 21)]),
  ),
  Linha(
    codigo: '102',
    nome: 'Recanto dos Sabiás',
    defasagemMin: 11,
    sentidos: _idaEVolta('Recanto dos Sabiás', 'Terminal Central', const [Parada(6, 0), Parada(29, 26)]),
  ),
  Linha(
    codigo: '205',
    nome: 'Santo Amaro via Centro',
    defasagemMin: 13,
    sentidos: _idaEVolta('Santo Amaro/Via Centro', 'Terminal Central/Via Centro', const [
      Parada(6, 0),
      Parada(7, 4),
      Parada(30, 19),
    ]),
  ),
];

Ponto ponto(int id) => pontos.firstWhere((p) => p.id == id);

Linha linha(String codigo) => linhas.firstWhere((l) => l.codigo == codigo);

/// Linhas que param no ponto, na ordem da lista de linhas.
List<Linha> linhasDoPonto(int pontoId) =>
    [for (final l in linhas) if (l.sentidos.any((s) => s.paradas.any((p) => p.pontoId == pontoId))) l];

/// Pontos a até [raioM] metros, do mais perto para o mais longe.
List<Ponto> pontosProximos({int raioM = 1000}) =>
    [...pontos.where((p) => p.distanciaM <= raioM)]..sort((a, b) => a.distanciaM.compareTo(b.distanciaM));

/// Ponto da linha mais perto do usuário.
Ponto pontoMaisProximo(Linha l) {
  final ids = {for (final s in l.sentidos) for (final p in s.paradas) p.pontoId};
  return [for (final id in ids) ponto(id)].reduce((a, b) => a.distanciaM <= b.distanciaM ? a : b);
}

/// Próxima saída do primeiro ponto do sentido, a partir de [agora].
DateTime proximaPartida(Linha l, DateTime agora) {
  final base = DateTime(agora.year, agora.month, agora.day, agora.hour);
  var partida = base.add(Duration(minutes: l.defasagemMin % l.intervaloMin));
  while (partida.isBefore(agora)) {
    partida = partida.add(Duration(minutes: l.intervaloMin));
  }
  return partida;
}

/// Saída do início do [sentido] cujo ônibus ainda não passou pelo ponto.
DateTime partidaParaPonto(Linha l, Sentido sentido, int pontoId, DateTime agora) {
  final offset = sentido.paradas.firstWhere((p) => p.pontoId == pontoId, orElse: () => sentido.paradas.first).minutosDoInicio;
  var partida = proximaPartida(l, agora.subtract(Duration(minutes: offset)));
  while (partida.add(Duration(minutes: offset)).isBefore(agora)) {
    partida = partida.add(Duration(minutes: l.intervaloMin));
  }
  return partida;
}

/// Minutos até o próximo ônibus da linha passar no ponto (no primeiro sentido que para nele).
int minutosAteChegada(Linha l, int pontoId, DateTime agora) {
  final sentido = l.sentidos.firstWhere((s) => s.paradas.any((p) => p.pontoId == pontoId), orElse: () => l.sentidos.first);
  final offset = sentido.paradas.firstWhere((p) => p.pontoId == pontoId, orElse: () => sentido.paradas.first).minutosDoInicio;
  final chegada = partidaParaPonto(l, sentido, pontoId, agora).add(Duration(minutes: offset));
  return chegada.difference(agora).inMinutes;
}

/// Locais sugeridos na busca de rota além dos salvos (buscas recentes).
const locaisRecentes = <LocalSalvo>[
  LocalSalvo(rotulo: RotuloLocal.favorito, nome: 'Casa do Pastel', endereco: 'Alameda Jaburu, 409', minutos: 54),
  LocalSalvo(rotulo: RotuloLocal.favorito, nome: 'Rua Raquel Rodrigues, 510', endereco: 'Londrina - PR', minutos: 48),
  LocalSalvo(rotulo: RotuloLocal.favorito, nome: 'Rua Sami Zahir, 600', endereco: 'Londrina - PR', minutos: 32),
  LocalSalvo(
    rotulo: RotuloLocal.favorito,
    nome: 'Edifício Tom Jobim',
    endereco: 'Rua Nossa Senhora das Graças, 761',
    minutos: 28,
  ),
  LocalSalvo(
    rotulo: RotuloLocal.favorito,
    nome: 'Comercial Montes Claros',
    endereco: 'Avenida Gonçalves Dias, 864',
    minutos: 55,
  ),
];

/// As três opções que a busca de rota sempre devolve (buscar-rota03).
List<Rota> rotasSimuladas(String destino) => [
      Rota([
        const Caminhada(minutos: 1, metros: 70, ate: 'Rua das Azaleias, 111'),
        const Onibus(
          minutos: 33,
          linha: '123',
          sentido: 'Terminal Central',
          paradas: ['Rua Piauí, 104', 'Rua Mato Grosso, 105', 'Rua Goiás, 106', 'Rua Sergipe, 107', 'Rua Tocantins, 108'],
          desembarque: 'Rua Amapá, 757',
          chegadas: ['7:10', '7:20', '7:30'],
        ),
        Caminhada(minutos: 8, metros: 400, ate: destino),
      ]),
      Rota([
        const Caminhada(minutos: 1, metros: 70, ate: 'Rua das Azaleias, 111'),
        const Onibus(
          minutos: 28,
          linha: '456',
          sentido: 'Avenida Central',
          paradas: [
            'Rua das Orquídeas, 1979',
            'Alameda dos Ipês, 321',
            'Avenida Brasil, 1202',
            'Avenida Brasil, 1498',
            'Avenida Brasil, 1657',
            'Rua Lavras do Sutil, 308',
            'Rua Estevão Pereira, 15',
            'Praça Maria Taquara',
            'Rua dos Professores, 830',
            'Rua João Ubaldo Ribeiro, 73',
            'E.M.E.B. Prof. João Rafael Carvalho',
          ],
          desembarque: 'Rua Uruguai, 625',
          chegadas: ['7:10', '7:20', '7:40'],
        ),
        const Baldeacao(),
        const Onibus(
          minutos: 33,
          linha: '123',
          sentido: 'Terminal Central',
          paradas: [
            'Rua Pará, 90',
            'Rua Maranhão, 210',
            'Rua Pernambuco, 402',
            'Rua Alagoas, 55',
            'Rua Ceará, 318',
            'Rua Bahia, 77',
            'Rua Paraíba, 640',
          ],
          desembarque: 'Rua Amapá, 757',
          chegadas: ['7:10', '7:20', '7:40'],
        ),
        Caminhada(minutos: 8, metros: 400, ate: destino),
      ]),
      Rota([
        const Caminhada(minutos: 1, metros: 70, ate: 'Rua das Azaleias, 111'),
        const Onibus(
          minutos: 40,
          linha: '456',
          sentido: 'Avenida Central',
          paradas: ['Rua das Orquídeas, 1979', 'Alameda dos Ipês, 321', 'Avenida Brasil, 1202'],
          desembarque: 'Terminal Central',
          chegadas: ['7:15', '7:35', '7:55'],
        ),
        const Baldeacao(),
        const Onibus(
          minutos: 55,
          linha: '123',
          sentido: 'Jardim Santa Marta',
          paradas: ['Avenida Brasil, 109', 'Rua Tocantins, 108', 'Rua Sergipe, 107'],
          desembarque: 'Rua Goiás, 106',
          chegadas: ['8:05', '8:15', '8:25'],
        ),
        const Baldeacao(),
        const Onibus(
          minutos: 43,
          linha: '789',
          sentido: 'Terminal Central',
          paradas: ['Rua Mato Grosso, 105'],
          desembarque: 'Rua Amapá, 757',
          chegadas: ['9:00', '9:10', '9:20'],
        ),
        Caminhada(minutos: 1, metros: 60, ate: destino),
      ]),
    ];

/// Cor do cartão por tipo, como no protótipo.
Color corDoCartao(TipoCartao tipo) => switch (tipo) {
      TipoCartao.integral => const Color(0xFFBF271D),
      TipoCartao.estudante => const Color(0xFF2E7D32),
    };
