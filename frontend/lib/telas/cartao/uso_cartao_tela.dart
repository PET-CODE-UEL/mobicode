import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../dados/conta.dart';
import '../../dados/formatos.dart';
import '../../dados/modelos.dart';
import '../../navegacao.dart';
import '../../tema.dart';
import '../../widgets/componentes.dart';

/// Pede o NFC na primeira vez (popup NFC) e abre o cartão virtual.
Future<void> usarCartao(BuildContext context, Cartao cartao) async {
  if (!conta.nfcAtivo.value) {
    final ativar = await mostrarPopup(
      context,
      titulo: 'NFC necessário',
      texto: 'Para usar o cartão com o celular você precisa ativar a função NFC do seu celular. Quer fazer isso?',
      acao: 'Sim, ativar NFC',
      voltar: 'Não, voltar para "Cartão Transporte"',
    );
    if (!ativar) return;
    conta.nfcAtivo.value = true;
  }
  if (context.mounted) await abrirTelaCheia(context, UsoCartaoTela(cartao));
}

/// Cartão virtual deitado, para mostrar ao motorista (cartão-usando).
class UsoCartaoTela extends StatefulWidget {
  const UsoCartaoTela(this.cartao, {super.key});

  final Cartao cartao;

  @override
  State<UsoCartaoTela> createState() => _UsoCartaoTelaState();
}

class _UsoCartaoTelaState extends State<UsoCartaoTela> {
  /// Sem NFC de verdade, a leitura da catraca é um botão.
  Future<void> _simularLeitura() async {
    final passou = conta.usar(widget.cartao);
    await mostrarPopup(
      context,
      titulo: passou ? 'Passagem liberada' : 'Saldo insuficiente',
      texto: passou
          ? 'Foi descontado 1 crédito. Restam ${creditos(widget.cartao.creditos)} no cartão ${widget.cartao.numero}.'
          : 'O cartão ${widget.cartao.numero} não tem créditos. Faça uma recarga para continuar.',
      acao: 'OK',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.cartao;
    final estudante = c.tipo == TipoCartao.estudante;
    final cor = estudante ? Cores.verde : Cores.erro;
    return Scaffold(
      appBar: const Cabecalho('Usar cartão'),
      body: SignalBuilder(
        builder: (context) {
          final perfil = conta.perfil.value;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
            children: [
              Text(
                'Mostre essa tela ao motorista e encoste o celular no leitor da catraca',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Cores.textoSecundario),
              ),
              const SizedBox(height: 20),
              Container(
                height: 520,
                decoration: BoxDecoration(
                  color: Cores.superficie,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 3))],
                ),
                padding: const EdgeInsets.all(24),
                // Girado 90°: o topo do cartão deitado fica à direita da tela
                child: RotatedBox(
                  quarterTurns: 1,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Symbols.contactless_rounded, size: 44, color: Cores.textoSecundario, weight: 300),
                            const Spacer(),
                            FittedBox(
                              child: Text(
                                estudante ? 'ESCOLAR' : 'INTEGRAL',
                                style: TextStyle(fontSize: 44, fontWeight: FontWeight.w700, color: cor, height: 1),
                              ),
                            ),
                            FittedBox(
                              child: Text(
                                estudante ? 'SISTEMA ${c.isencao == 'INTEGRAL' ? '100' : '50'}%' : 'SISTEMA',
                                style: TextStyle(fontSize: 44, fontWeight: FontWeight.w700, color: cor, height: 1.1),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(c.numero, style: const TextStyle(fontSize: 18, letterSpacing: 2)),
                            FittedBox(
                              child: Text(
                                (perfil?.nomeCompleto ?? '').toUpperCase(),
                                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w500, color: Cores.escuro),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        width: 150,
                        height: 170,
                        decoration: BoxDecoration(color: Cores.tealFundo, borderRadius: BorderRadius.circular(14)),
                        child: Icon(Symbols.person_rounded, size: 110, color: Cores.teal, fill: 1),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              BotaoContorno(
                'Simular leitura na catraca',
                icone: Symbols.contactless_rounded,
                aoTocar: _simularLeitura,
              ),
            ],
          );
        },
      ),
    );
  }
}
