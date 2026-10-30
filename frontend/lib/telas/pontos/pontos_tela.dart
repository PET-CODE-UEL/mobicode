import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../dados/conta.dart';
import '../../dados/formatos.dart';
import '../../dados/modelos.dart';
import '../../dados/rede.dart';
import '../../navegacao.dart';
import '../../tema.dart';
import '../../widgets/componentes.dart';
import '../linhas/linhas_tela.dart';
import 'ponto_detalhe_tela.dart';

class PontosTela extends StatefulWidget {
  const PontosTela({super.key});

  @override
  State<PontosTela> createState() => _PontosTelaState();
}

class _PontosTelaState extends State<PontosTela> {
  final _busca = TextEditingController();
  var _todosSalvos = false;

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final termo = _busca.text.trim().toLowerCase();
    return Scaffold(
      appBar: const Cabecalho('Pontos'),
      body: SignalBuilder(
        builder: (context) {
          final salvos = [for (final id in conta.pontosSalvos.value) ponto(id)];
          final encontrados = [...pontos.where((p) => p.nome.toLowerCase().contains(termo))]
            ..sort((a, b) => a.distanciaM.compareTo(b.distanciaM));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            children: [
              CampoBusca(controller: _busca, dica: 'Pesquise um ponto de ônibus', aoMudar: (_) => setState(() {})),
              const SizedBox(height: 24),
              if (termo.isNotEmpty) ...[
                TituloSecao('Resultados (${encontrados.length})', icone: Symbols.search_rounded),
                if (encontrados.isEmpty)
                  const Vazio('Nenhum ponto encontrado')
                else
                  Caixa(children: [for (final p in encontrados) ItemPonto(p)]),
              ] else ...[
                if (salvos.isNotEmpty) ...[
                  const TituloSecao('Pontos salvos', icone: Symbols.star_rounded),
                  Caixa(
                    children: [
                      for (final p in _todosSalvos ? salvos : salvos.take(3)) ItemPonto(p),
                      if (salvos.length > 3)
                        LinkAcao(
                          _todosSalvos ? 'Ver menos' : 'Ver todos',
                          aoTocar: () => setState(() => _todosSalvos = !_todosSalvos),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
                const TituloSecao('Pontos próximos (até 1km)', icone: Symbols.location_on_rounded),
                Caixa(children: [for (final p in pontosProximos()) ItemPonto(p)]),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Ponto com até três números de linha e a distância.
class ItemPonto extends StatelessWidget {
  const ItemPonto(this.ponto, {super.key});

  final Ponto ponto;

  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (context) {
        final doPonto = linhasDoPonto(ponto.id);
        final salvas = conta.linhasSalvas.value;
        // As linhas salvas aparecem primeiro
        final ordenadas = [...doPonto.where((l) => salvas.contains(l.codigo)), ...doPonto.where((l) => !salvas.contains(l.codigo))];
        return ItemLista(
          titulo: ponto.nome,
          fim: distancia(ponto.distanciaM),
          abaixo: Row(
            children: [
              for (final l in ordenadas.take(3)) ...[
                ChipLinha(l.codigo, pequeno: true, destaque: salvas.contains(l.codigo), cor: l.cor),
                const SizedBox(width: 6),
              ],
              if (ordenadas.length > 3)
                Text(
                  '+${ordenadas.length - 3} ${ordenadas.length - 3 == 1 ? 'linha' : 'linhas'}',
                  style: TextStyle(fontSize: 14, color: Cores.placeholder),
                ),
            ],
          ),
          aoTocar: () => abrir(context, PontoDetalheTela(ponto)),
        );
      },
    );
  }
}
