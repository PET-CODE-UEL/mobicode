import 'package:flutter/material.dart';

import '../tema.dart';

/// Metade de cima ou de baixo de um [Trilho]. Pontilhado é trecho a pé.
enum Traco { nenhum, solido, pontilhado }

/// Trecho da linha do tempo vertical (paradas da linha, passos da rota), com bolinha ou
/// ícone no meio.
class Trilho extends StatelessWidget {
  const Trilho({
    super.key,
    this.cima = Traco.solido,
    this.baixo = Traco.solido,
    this.marcador = false,
    this.apagado = false,
    this.icone,
  });

  final Traco cima;
  final Traco baixo;
  final bool marcador;

  /// Parte já percorrida, em teal claro.
  final bool apagado;

  /// Ícone no lugar da bolinha (casa, pessoa andando, ônibus, avatar).
  final Widget? icone;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          children: [
            Expanded(child: _traco(cima)),
            Expanded(child: _traco(baixo)),
          ],
        ),
        if (icone != null)
          icone!
        else if (marcador)
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: apagado ? Cores.tealFundo : Cores.teal, width: 5),
            ),
          ),
      ],
    );
  }

  Widget _traco(Traco traco) => switch (traco) {
        Traco.nenhum => const SizedBox(),
        Traco.solido => Container(width: 7, color: apagado ? Cores.tealFundo : Cores.teal),
        Traco.pontilhado => LayoutBuilder(
            builder: (context, limites) => Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var i = 0; i < (limites.maxHeight / 11).floor(); i++)
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(color: Cores.borda, shape: BoxShape.circle),
                  ),
              ],
            ),
          ),
      };
}
