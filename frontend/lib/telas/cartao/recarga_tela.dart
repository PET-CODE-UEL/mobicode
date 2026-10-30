import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../dados/conta.dart';
import '../../dados/formatos.dart';
import '../../dados/modelos.dart';
import '../../tema.dart';
import '../../widgets/componentes.dart';

/// Escolhe cartão e quantidade de créditos (cartão-recarga). O pagamento é simulado:
/// no app real ele sai para uma página externa.
class RecargaTela extends StatefulWidget {
  const RecargaTela({super.key});

  @override
  State<RecargaTela> createState() => _RecargaTelaState();
}

class _RecargaTelaState extends State<RecargaTela> {
  var _indice = 0;
  var _quantidade = 5;
  var _pagando = false;

  static const _minimo = 1;
  static const _maximo = 50;

  Future<void> _pagar(Cartao cartao) async {
    final ir = await mostrarPopup(
      context,
      texto: 'Seu pagamento será feito fora do aplicativo. Toque no botão para ser redirecionado para a página externa',
      acao: 'REALIZAR PAGAMENTO',
      iconeAcao: Symbols.open_in_new_rounded,
      voltar: 'Cancelar e voltar',
    );
    if (!ir || !mounted) return;

    setState(() => _pagando = true);
    // Simula a ida e a volta da página de pagamento
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    conta.recarregar(cartao, _quantidade);
    setState(() => _pagando = false);

    await mostrarPopup(
      context,
      titulo: 'Recarga confirmada!',
      texto: '${creditos(_quantidade)} no cartão ${cartao.numero}. Saldo atual: ${creditos(cartao.creditos)}',
      acao: 'Voltar para o cartão',
      fecharTocandoFora: false,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Cabecalho('Recarga de créditos'),
      body: SignalBuilder(
        builder: (context) {
          final cartoes = conta.cartoes.value;
          if (cartoes.isEmpty) return const Center(child: Text('Nenhum cartão na conta'));
          final cartao = cartoes[_indice.clamp(0, cartoes.length - 1)];
          final total = _quantidade * cartao.tipo.tarifa;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 28),
            children: [
              Caixa(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                divisorias: false,
                children: [
                  const Text('Escolha o cartão para recarregar', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      for (var i = 0; i < cartoes.length; i++) ...[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(
                          child: _OpcaoCartao(
                            cartao: cartoes[i],
                            escolhido: cartoes[i] == cartao,
                            aoTocar: () => setState(() => _indice = i),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Divider(height: 36, color: Cores.borda),
                  Text('Saldo atual', textAlign: TextAlign.center, style: TextStyle(color: Cores.textoSecundario, fontSize: 15)),
                  Text(
                    '${creditos(cartao.creditos)} · ${cartao.numero}',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500, color: Cores.tealEscuro),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Caixa(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                divisorias: false,
                children: [
                  const Text(
                    'Escolha a quantidade de créditos',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: 'Menos um crédito',
                        onPressed: _quantidade > _minimo ? () => setState(() => _quantidade--) : null,
                        icon: const Icon(Symbols.do_not_disturb_on_rounded, size: 34, weight: 300),
                        color: Cores.teal,
                      ),
                      SizedBox(
                        width: 80,
                        child: Text(
                          '$_quantidade',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 42, color: Cores.escuro),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Mais um crédito',
                        onPressed: _quantidade < _maximo ? () => setState(() => _quantidade++) : null,
                        icon: const Icon(Symbols.add_circle_rounded, size: 34, weight: 300),
                        color: Cores.teal,
                      ),
                    ],
                  ),
                  Divider(height: 32, color: Cores.borda),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Text('Valor a pagar', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            reais(total),
                            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500, color: Cores.tealEscuro),
                          ),
                          Text(
                            '${reais(cartao.tipo.tarifa)} por crédito',
                            style: TextStyle(fontSize: 12, color: Cores.textoSecundario),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Botao(
                'IR PARA PAGAMENTO',
                iconeFinal: Symbols.open_in_new_rounded,
                carregando: _pagando,
                aoTocar: () => _pagar(cartao),
              ),
              const SizedBox(height: 10),
              Text(
                _pagando ? 'Aguardando confirmação do pagamento...' : 'Você será redirecionado para fora do aplicativo',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Cores.placeholder),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OpcaoCartao extends StatelessWidget {
  const _OpcaoCartao({required this.cartao, required this.escolhido, required this.aoTocar});

  final Cartao cartao;
  final bool escolhido;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: escolhido ? Cores.fundo : null,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: escolhido ? Cores.borda : Colors.transparent),
      ),
      child: Material(
        color: escolhido ? Cores.laranja : const Color(0xFF99A6A8),
        elevation: escolhido ? 2 : 0,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: aoTocar,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  cartao.tipo == TipoCartao.integral ? Symbols.directions_bus_rounded : Symbols.school_rounded,
                  color: Colors.white,
                  size: 26,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    cartao.tipo.rotulo,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 17),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
