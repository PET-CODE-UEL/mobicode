import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../auth/sessao.dart';
import '../../dados/conta.dart';
import '../../dados/formatos.dart';
import '../../dados/modelos.dart';
import '../../dados/rede.dart';
import '../../dados/relogio.dart';
import '../../navegacao.dart';
import '../../tema.dart';
import '../../widgets/componentes.dart';
import '../../widgets/mapa.dart';
import '../../widgets/trilho.dart';
import '../pontos/ponto_detalhe_tela.dart';

/// Sentido da linha, com as paradas e o horário do próximo ônibus em cada uma (linha-detalhe).
class LinhaDetalheTela extends StatefulWidget {
  const LinhaDetalheTela(this.linha, {super.key});

  final Linha linha;

  @override
  State<LinhaDetalheTela> createState() => _LinhaDetalheTelaState();
}

class _LinhaDetalheTelaState extends State<LinhaDetalheTela> {
  var _sentido = 0;
  var _anteriores = false;

  @override
  Widget build(BuildContext context) {
    final l = widget.linha;
    return Scaffold(
      appBar: const Cabecalho('Linhas'),
      body: MapaComFolha(
        imagem: 'assets/imagens/mapa-linha.jpg',
        alinhamento: const Alignment(0.2, -0.75),
        folha: (context, controller) => SignalBuilder(
          builder: (context) {
            final sentido = l.sentidos[_sentido];
            final paradas = sentido.paradas;
            final perto = paradas.reduce((a, b) => ponto(a.pontoId).distanciaM <= ponto(b.pontoId).distanciaM ? a : b);
            final iPerto = paradas.indexOf(perto);
            final partida = partidaParaPonto(l, sentido, perto.pontoId, agora.value);
            final inicio = _anteriores ? 0 : iPerto;
            final salva = conta.linhasSalvas.value.contains(l.codigo);

            return ListView(
              controller: controller,
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                const AlcaFolha(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 4, 12),
                  child: Row(
                    children: [
                      Transform.scale(scale: 1.3, child: ChipLinha(l.codigo, destaque: true, cor: l.cor)),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.nome, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
                            _SeletorSentido(
                              linha: l,
                              atual: _sentido,
                              aoMudar: (i) => setState(() {
                                _sentido = i;
                                _anteriores = false;
                              }),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: salva ? 'Remover das linhas salvas' : 'Salvar linha',
                        onPressed: () {
                          if (sessao.usuario.value == null) {
                            avisar(context, 'Entre na sua conta para salvar linhas');
                            return;
                          }
                          conta.alternarLinha(l.codigo);
                          avisar(context, salva ? 'Linha removida das salvas' : 'Linha salva');
                        },
                        icon: Icon(Symbols.star_rounded, fill: salva ? 1 : 0, color: Cores.laranja, size: 28),
                      ),
                      BotaoFechar(aoTocar: () => Navigator.of(context).maybePop()),
                    ],
                  ),
                ),
                Divider(height: 1, indent: 16, endIndent: 16, color: Cores.borda),
                if (iPerto > 0)
                  InkWell(
                    onTap: () => setState(() => _anteriores = !_anteriores),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
                      child: Row(
                        children: [
                          Icon(_anteriores ? Symbols.expand_less_rounded : Symbols.expand_more_rounded, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            _anteriores ? 'Esconder paradas anteriores' : 'Ver paradas anteriores',
                            style: const TextStyle(fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  ),
                for (var i = inicio; i < paradas.length; i++)
                  _ParadaLinha(
                    parada: paradas[i],
                    horario: partida.add(Duration(minutes: paradas[i].minutosDoInicio)),
                    posicao: i == inicio
                        ? _Posicao.primeira
                        : i == paradas.length - 1
                            ? _Posicao.ultima
                            : _Posicao.meio,
                    maisProxima: i == iPerto,
                    passada: i < iPerto,
                    terminal: i == paradas.length - 1,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SeletorSentido extends StatelessWidget {
  const _SeletorSentido({required this.linha, required this.atual, required this.aoMudar});

  final Linha linha;
  final int atual;
  final ValueChanged<int> aoMudar;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      initialValue: atual,
      onSelected: aoMudar,
      position: PopupMenuPosition.under,
      tooltip: 'Trocar sentido',
      itemBuilder: (_) => [
        for (var i = 0; i < linha.sentidos.length; i++) PopupMenuItem(value: i, child: Text(linha.sentidos[i].descricao)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(Symbols.swap_vert_rounded, color: Cores.tealEscuro, size: 18),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                linha.sentidos[atual].descricao,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, color: Cores.tealEscuro),
              ),
            ),
            Icon(Symbols.expand_more_rounded, color: Cores.tealEscuro, size: 18),
          ],
        ),
      ),
    );
  }
}

enum _Posicao { primeira, meio, ultima }

class _ParadaLinha extends StatelessWidget {
  const _ParadaLinha({
    required this.parada,
    required this.horario,
    required this.posicao,
    required this.maisProxima,
    required this.passada,
    required this.terminal,
  });

  final Parada parada;
  final DateTime horario;
  final _Posicao posicao;
  final bool maisProxima;
  final bool passada;
  final bool terminal;

  @override
  Widget build(BuildContext context) {
    final p = ponto(parada.pontoId);
    return InkWell(
      onTap: () => abrir(context, PontoDetalheTela(p)),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 56,
              child: Trilho(
                cima: posicao == _Posicao.primeira ? Traco.nenhum : Traco.solido,
                baixo: posicao == _Posicao.ultima ? Traco.nenhum : Traco.solido,
                marcador: maisProxima || terminal,
                apagado: passada,
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.fromLTRB(14, 16, 8, 16),
                decoration: BoxDecoration(
                  color: maisProxima ? Cores.fundo : null,
                  borderRadius: maisProxima ? BorderRadius.circular(12) : null,
                  border: maisProxima ? null : Border(bottom: BorderSide(color: Cores.borda)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (maisProxima) ...[
                                Icon(Symbols.star_rounded, fill: 1, color: Cores.laranja, size: 22),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: Text(
                                  p.nome,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: maisProxima || terminal ? FontWeight.w700 : FontWeight.w400,
                                    color: passada ? Cores.placeholder : Cores.texto,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (maisProxima)
                            Text(
                              'Ponto mais próximo',
                              style: TextStyle(fontSize: 14, color: Cores.textoSecundario),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      hora(horario),
                      style: TextStyle(
                        fontSize: maisProxima ? 19 : 15,
                        color: passada ? Cores.placeholder : Cores.textoSecundario,
                      ),
                    ),
                    Icon(Symbols.chevron_right_rounded, color: Cores.textoSecundario, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
