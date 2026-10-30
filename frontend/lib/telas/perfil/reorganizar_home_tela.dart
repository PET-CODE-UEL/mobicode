import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../dados/conta.dart';
import '../../dados/modelos.dart';
import '../../tema.dart';
import '../../widgets/componentes.dart';

/// Arrasta para reordenar e o olho esconde o bloco da página inicial (reorganizar-home).
class ReorganizarHomeTela extends StatelessWidget {
  const ReorganizarHomeTela({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Cabecalho('Organizar página inicial'),
      body: SignalBuilder(
        builder: (context) {
          final ordem = conta.ordemHome.value;
          final ocultos = conta.ocultosHome.value;
          return ReorderableListView(
            padding: const EdgeInsets.fromLTRB(12, 24, 12, 24),
            buildDefaultDragHandles: false,
            onReorderItem: (de, para) {
              final lista = [...ordem];
              lista.insert(para, lista.removeAt(de));
              conta.ordemHome.value = lista;
            },
            children: [
              for (var i = 0; i < ordem.length; i++)
                _Bloco(
                  key: ValueKey(ordem[i]),
                  bloco: ordem[i],
                  indice: i,
                  oculto: ocultos.contains(ordem[i]),
                  aoAlternar: () => conta.ocultosHome.value = ocultos.contains(ordem[i])
                      ? {...ocultos}.difference({ordem[i]})
                      : {...ocultos, ordem[i]},
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Bloco extends StatelessWidget {
  const _Bloco({super.key, required this.bloco, required this.indice, required this.oculto, required this.aoAlternar});

  final BlocoHome bloco;
  final int indice;
  final bool oculto;
  final VoidCallback aoAlternar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Cores.superficie,
        elevation: 1,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  bloco.rotulo,
                  style: TextStyle(fontSize: 17, color: oculto ? Cores.placeholder : Cores.texto),
                ),
              ),
              IconButton(
                tooltip: oculto ? 'Mostrar na página inicial' : 'Esconder da página inicial',
                onPressed: aoAlternar,
                icon: Icon(
                  oculto ? Symbols.visibility_off_rounded : Symbols.visibility_rounded,
                  color: oculto ? Cores.placeholder : Cores.teal,
                ),
              ),
              ReorderableDragStartListener(
                index: indice,
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Symbols.drag_handle_rounded, color: Cores.placeholder),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
