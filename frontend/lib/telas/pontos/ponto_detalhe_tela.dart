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
import '../linhas/linha_detalhe_tela.dart';
import '../rota/buscar_rota_tela.dart';

/// Linhas que passam no ponto e quanto falta para cada uma (ponto-detalhe).
class PontoDetalheTela extends StatefulWidget {
  const PontoDetalheTela(this.ponto, {super.key});

  final Ponto ponto;

  @override
  State<PontoDetalheTela> createState() => _PontoDetalheTelaState();
}

class _PontoDetalheTelaState extends State<PontoDetalheTela> {
  String? _filtro;
  var _anteriores = false;

  void _alternarSalvo(bool salvo) {
    if (sessao.usuario.value == null) {
      avisar(context, 'Entre na sua conta para salvar pontos');
      return;
    }
    conta.alternarPonto(widget.ponto.id);
    avisar(context, salvo ? 'Ponto removido dos salvos' : 'Ponto salvo');
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.ponto;
    final doPonto = linhasDoPonto(p.id);
    return Scaffold(
      appBar: const Cabecalho('Pontos'),
      body: MapaComFolha(
        imagem: 'assets/imagens/mapa-rota.jpg',
        alinhamento: const Alignment(0, -.2),
        tamanhoInicial: .82,
        folha: (context, controller) => SignalBuilder(
          builder: (context) {
            final salvo = conta.pontosSalvos.value.contains(p.id);
            final chegadas = [
              for (final l in doPonto)
                if (_filtro == null || _filtro == l.codigo) (l, minutosAteChegada(l, p.id, agora.value)),
            ]..sort((a, b) => a.$2.compareTo(b.$2));

            return ListView(
              controller: controller,
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                const AlcaFolha(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 8, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 24),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(color: const Color(0xFF1B5FA8), borderRadius: BorderRadius.circular(6)),
                        child: const Icon(Symbols.directions_bus_rounded, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.nome, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                              Text(
                                '${distancia(p.distanciaM)} de distância',
                                style: TextStyle(fontSize: 16, color: Cores.textoSecundario),
                              ),
                            ],
                          ),
                        ),
                      ),
                      BotaoFechar(aoTocar: () => Navigator.of(context).maybePop()),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _BotaoPequeno(
                        'Rotas até esse ponto',
                        icone: Symbols.directions_rounded,
                        aoTocar: () => abrirTelaCheia(
                          context,
                          BuscarRotaTela(
                            destino: LocalSalvo(rotulo: RotuloLocal.favorito, nome: p.nome, endereco: 'Londrina - PR'),
                          ),
                        ),
                      ),
                      _BotaoPequeno(
                        salvo ? 'Ponto salvo' : 'Salvar ponto',
                        icone: Symbols.star_rounded,
                        preenchido: salvo,
                        aoTocar: () => _alternarSalvo(salvo),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: Cores.borda),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 4),
                  child: Row(
                    children: [
                      for (final l in doPonto)
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: GestureDetector(
                            onTap: () => setState(() => _filtro = _filtro == l.codigo ? null : l.codigo),
                            child: Opacity(
                              opacity: _filtro == null || _filtro == l.codigo ? 1 : .35,
                              child: ChipLinha(l.codigo, destaque: _filtro == l.codigo, cor: l.cor),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => setState(() => _anteriores = !_anteriores),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 12, 16, 12),
                    child: Row(
                      children: [
                        Icon(_anteriores ? Symbols.expand_less_rounded : Symbols.expand_more_rounded, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          _anteriores ? 'Esconder chegadas anteriores' : 'Ver chegadas anteriores',
                          style: const TextStyle(fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_anteriores)
                  for (final (l, min) in chegadas)
                    ItemLista(
                      inicio: ChipLinha(l.codigo, cor: l.cor),
                      titulo: l.nome,
                      corTitulo: Cores.placeholder,
                      fim: 'há ${l.intervaloMin - min} min',
                      seta: false,
                    ),
                Divider(height: 1, color: Cores.borda),
                for (final (l, min) in chegadas) ...[
                  ItemLista(
                    inicio: ChipLinha(l.codigo, destaque: conta.linhasSalvas.value.contains(l.codigo), cor: l.cor),
                    titulo: l.nome,
                    fim: min == 0 ? 'Agora' : '$min min',
                    aoTocar: () => abrir(context, LinhaDetalheTela(l)),
                  ),
                  Divider(height: 1, color: Cores.borda),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BotaoPequeno extends StatelessWidget {
  const _BotaoPequeno(this.rotulo, {required this.icone, required this.aoTocar, this.preenchido = false});

  final String rotulo;
  final IconData icone;
  final VoidCallback aoTocar;
  final bool preenchido;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: aoTocar,
      icon: Icon(icone, size: 18, fill: preenchido ? 1 : 0),
      label: Text(rotulo),
      style: FilledButton.styleFrom(
        backgroundColor: Cores.laranja,
        elevation: 2,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontFamily: 'Figtree', fontSize: 14),
      ),
    );
  }
}
