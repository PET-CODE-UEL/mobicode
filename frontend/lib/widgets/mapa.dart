import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../tema.dart';

/// Mapa simulado: imagem estática do protótipo, com uma folha branca arrastável por cima.
class MapaComFolha extends StatelessWidget {
  const MapaComFolha({
    super.key,
    required this.imagem,
    required this.folha,
    this.alinhamento = Alignment.topCenter,
    this.tamanhoInicial = .62,
    this.tamanhoMinimo = .3,
    this.sobreMapa = const [],
  });

  final String imagem;
  final Alignment alinhamento;

  /// Conteúdo da folha. Precisa ser rolável com o controller recebido.
  final Widget Function(BuildContext context, ScrollController controller) folha;
  final double tamanhoInicial;
  final double tamanhoMinimo;

  /// Widgets posicionados sobre o mapa, ex.: o cartão de origem e destino.
  final List<Widget> sobreMapa;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: Image.asset(imagem, fit: BoxFit.cover, alignment: alinhamento)),
        ...sobreMapa,
        DraggableScrollableSheet(
          initialChildSize: tamanhoInicial,
          minChildSize: tamanhoMinimo,
          maxChildSize: .96,
          builder: (context, controller) => DecoratedBox(
            decoration: BoxDecoration(
              color: Cores.superficie,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -2))],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: folha(context, controller),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tracinho no topo da folha, indica que ela arrasta.
class AlcaFolha extends StatelessWidget {
  const AlcaFolha({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 10, bottom: 6),
        width: 50,
        height: 5,
        decoration: BoxDecoration(color: Cores.borda, borderRadius: BorderRadius.circular(3)),
      ),
    );
  }
}

class BotaoFechar extends StatelessWidget {
  const BotaoFechar({super.key, required this.aoTocar});

  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Fechar',
      onPressed: aoTocar,
      icon: Icon(Symbols.cancel_rounded, size: 32, weight: 300, color: Cores.escuro),
    );
  }
}
