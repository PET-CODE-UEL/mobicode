import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../dados/conta.dart';
import '../../dados/formatos.dart';
import '../../dados/modelos.dart';
import '../../dados/rede.dart';
import '../../dados/relogio.dart';
import '../../navegacao.dart';
import '../../tema.dart';
import '../../widgets/componentes.dart';
import 'linha_detalhe_tela.dart';

class LinhasTela extends StatefulWidget {
  const LinhasTela({super.key});

  @override
  State<LinhasTela> createState() => _LinhasTelaState();
}

class _LinhasTelaState extends State<LinhasTela> {
  final _busca = TextEditingController();
  var _todasSalvas = false;
  var _todas = false;

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final termo = _busca.text.trim().toLowerCase();
    return Scaffold(
      appBar: const Cabecalho('Linhas'),
      body: SignalBuilder(
        builder: (context) {
          final salvas = [for (final c in conta.linhasSalvas.value) linha(c)];
          final encontradas = [
            for (final l in linhas)
              if (l.codigo.contains(termo) || l.nome.toLowerCase().contains(termo)) l,
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            children: [
              CampoBusca(controller: _busca, dica: 'Pesquise uma linha de ônibus', aoMudar: (_) => setState(() {})),
              const SizedBox(height: 24),
              if (termo.isNotEmpty) ...[
                TituloSecao('Resultados (${encontradas.length})', icone: Symbols.search_rounded),
                if (encontradas.isEmpty)
                  const Vazio('Nenhuma linha encontrada')
                else
                  Caixa(children: [for (final l in encontradas) ItemLinha(l, mostrarPonto: false)]),
              ] else ...[
                if (salvas.isNotEmpty) ...[
                  const TituloSecao('Linhas salvas', icone: Symbols.star_rounded),
                  Caixa(
                    children: [
                      for (final l in _todasSalvas ? salvas : salvas.take(3)) ItemLinha(l),
                      if (salvas.length > 3)
                        LinkAcao(
                          _todasSalvas ? 'Ver menos' : 'Ver mais',
                          aoTocar: () => setState(() => _todasSalvas = !_todasSalvas),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
                const TituloSecao('Todas as linhas', icone: Symbols.directions_bus_rounded),
                Caixa(
                  children: [
                    for (final l in _todas ? linhas : linhas.take(3)) ItemLinha(l, mostrarPonto: false),
                    LinkAcao(_todas ? 'Ver menos' : 'Ver todas', aoTocar: () => setState(() => _todas = !_todas)),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Linha com o número, o nome e quantos minutos faltam para o próximo ônibus no ponto mais perto.
class ItemLinha extends StatelessWidget {
  const ItemLinha(this.linha, {super.key, this.mostrarPonto = true});

  final Linha linha;
  final bool mostrarPonto;

  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (context) {
        final perto = pontoMaisProximo(linha);
        final minutos = minutosAteChegada(linha, perto.id, agora.value);
        return ItemLista(
          inicio: ChipLinha(linha.codigo, destaque: conta.linhasSalvas.value.contains(linha.codigo), cor: linha.cor),
          titulo: linha.nome,
          subtitulo: mostrarPonto ? 'Ponto mais próximo - ${distancia(perto.distanciaM)}' : null,
          fim: minutos == 0 ? 'Agora' : '$minutos min',
          aoTocar: () => abrir(context, LinhaDetalheTela(linha)),
        );
      },
    );
  }
}

/// Campo de busca branco com lupa, das abas Linhas e Pontos.
class CampoBusca extends StatelessWidget {
  const CampoBusca({super.key, required this.controller, required this.dica, required this.aoMudar});

  final TextEditingController controller;
  final String dica;
  final ValueChanged<String> aoMudar;

  @override
  Widget build(BuildContext context) {
    final borda = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
      borderSide: BorderSide(color: Cores.borda),
    );
    return TextField(
      controller: controller,
      onChanged: aoMudar,
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 17),
      decoration: InputDecoration(
        filled: true,
        fillColor: Cores.superficie,
        hintText: dica,
        hintStyle: TextStyle(fontSize: 17, color: Cores.placeholder),
        prefixIcon: Icon(Symbols.search_rounded, color: Cores.escuro),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Limpar',
                icon: Icon(Symbols.close_rounded, color: Cores.textoSecundario),
                onPressed: () {
                  controller.clear();
                  aoMudar('');
                },
              ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: borda,
        enabledBorder: borda,
        focusedBorder: borda.copyWith(borderSide: BorderSide(color: Cores.teal, width: 2)),
      ),
    );
  }
}
