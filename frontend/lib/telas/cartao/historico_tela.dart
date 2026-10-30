import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../dados/conta.dart';
import '../../dados/formatos.dart';
import '../../dados/modelos.dart';
import '../../tema.dart';
import '../../widgets/componentes.dart';

enum _Periodo {
  todo('Todo o período', null),
  mes('Últimos 30 dias', 30),
  semestre('Últimos 6 meses', 182),
  ano('Último ano', 365);

  const _Periodo(this.rotulo, this.dias);

  final String rotulo;
  final int? dias;
}

/// Recargas feitas, filtráveis por período e tipo de cartão (histórico).
class HistoricoTela extends StatefulWidget {
  const HistoricoTela({super.key});

  @override
  State<HistoricoTela> createState() => _HistoricoTelaState();
}

class _HistoricoTelaState extends State<HistoricoTela> {
  var _periodo = _Periodo.todo;
  TipoCartao? _tipo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Cabecalho('Histórico de compras'),
      body: SignalBuilder(
        builder: (context) {
          final hoje = DateTime.now();
          final lista = [
            for (final m in conta.movimentos.value)
              if ((_periodo.dias == null || hoje.difference(m.data).inDays <= _periodo.dias!) &&
                  (_tipo == null || m.tipo == _tipo))
                m,
          ]..sort((a, b) => b.data.compareTo(a.data));

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: FiltroMenu<_Periodo>(
                      icone: Symbols.calendar_today_rounded,
                      valor: _periodo,
                      opcoes: {for (final p in _Periodo.values) p: p.rotulo},
                      aoMudar: (p) => setState(() => _periodo = p),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FiltroMenu<TipoCartao?>(
                      icone: Symbols.filter_alt_rounded,
                      valor: _tipo,
                      opcoes: {null: 'Todos os tipos', for (final t in TipoCartao.values) t: t.rotulo},
                      aoMudar: (t) => setState(() => _tipo = t),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Caixa(
                children: [
                  Container(
                    color: Cores.cabecalhoTabela,
                    child: const _Linha(['Data', 'Tipo', 'Qtde.', 'Valor'], cabecalho: true),
                  ),
                  if (lista.isEmpty)
                    Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Nenhuma compra nesse filtro',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Cores.placeholder),
                      ),
                    ),
                  for (final m in lista) _Linha([data(m.data), m.tipo.rotulo, creditos(m.creditos), reais(m.valor)]),
                ],
              ),
              const SizedBox(height: 18),
              BotaoContorno(
                'EXPORTAR COMO PDF',
                icone: Symbols.download_rounded,
                iconeFinal: Symbols.chevron_right_rounded,
                aoTocar: lista.isEmpty ? null : () => avisar(context, 'PDF com ${lista.length} compras gerado (simulado)'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha(this.colunas, {this.cabecalho = false});

  final List<String> colunas;
  final bool cabecalho;

  static const _pesos = [27, 25, 26, 22];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: cabecalho ? 14 : 18),
      child: Row(
        children: [
          for (var i = 0; i < colunas.length; i++)
            Expanded(
              flex: _pesos[i],
              child: Text(
                colunas[i],
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: cabecalho ? 15 : 13.5,
                  fontWeight: !cabecalho && i == 1 ? FontWeight.w600 : FontWeight.w400,
                  color: !cabecalho && i == 1 ? Cores.textoSecundario : Cores.texto,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
