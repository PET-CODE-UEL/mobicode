import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../dados/modelos.dart';
import '../dados/rede.dart';
import '../tema.dart';

/// Cartões da conta um de cada vez, com o próximo aparecendo atrás e a seta para trocar.
class CarrosselCartoes extends StatefulWidget {
  const CarrosselCartoes({super.key, required this.cartoes, required this.aoUsar});

  final List<Cartao> cartoes;
  final ValueChanged<Cartao> aoUsar;

  @override
  State<CarrosselCartoes> createState() => _CarrosselCartoesState();
}

class _CarrosselCartoesState extends State<CarrosselCartoes> {
  var _indice = 0;

  void _proximo([int passo = 1]) {
    setState(() => _indice = (_indice + passo) % widget.cartoes.length);
  }

  @override
  Widget build(BuildContext context) {
    final cartoes = widget.cartoes;
    if (cartoes.isEmpty) return const SizedBox.shrink();
    final indice = _indice.clamp(0, cartoes.length - 1);
    final atual = cartoes[indice];
    final varios = cartoes.length > 1;
    final outros = cartoes.fold(0, (soma, c) => soma + c.creditos) - atual.creditos;

    return GestureDetector(
      onHorizontalDragEnd: varios
          ? (d) {
              final v = d.primaryVelocity ?? 0;
              if (v.abs() > 200) _proximo(v < 0 ? 1 : cartoes.length - 1);
            }
          : null,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (varios)
            Positioned(
              right: 0,
              top: 14,
              bottom: 14,
              width: 70,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color.lerp(corDoCartao(cartoes[(indice + 1) % cartoes.length].tipo), Colors.white, .45),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.only(right: varios ? 30 : 0),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: CartaoTransporte(
                key: ValueKey(atual.numero),
                cartao: atual,
                posicao: varios ? '${indice + 1} de ${cartoes.length}' : null,
                outrosCreditos: outros,
                aoUsar: () => widget.aoUsar(atual),
              ),
            ),
          ),
          if (varios)
            Positioned(
              right: 12,
              top: 0,
              bottom: 40,
              child: Center(
                child: Material(
                  color: Colors.white.withValues(alpha: .9),
                  shape: CircleBorder(side: BorderSide(color: Cores.textoSecundario)),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _proximo,
                    child: Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Symbols.chevron_right_rounded, color: Cores.textoSecundario),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CartaoTransporte extends StatelessWidget {
  const CartaoTransporte({super.key, required this.cartao, this.posicao, this.outrosCreditos = 0, this.aoUsar});

  final Cartao cartao;

  /// "1 de 2"
  final String? posicao;
  final int outrosCreditos;
  final VoidCallback? aoUsar;

  @override
  Widget build(BuildContext context) {
    const branco = Colors.white;
    return Material(
      color: corDoCartao(cartao.tipo),
      elevation: 3,
      shadowColor: Colors.black38,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: aoUsar,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const _Londrina(),
                      const Spacer(),
                      if (posicao != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: branco.withValues(alpha: .22),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(posicao!, style: const TextStyle(color: branco, fontSize: 11)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${cartao.creditos}',
                        style: const TextStyle(color: branco, fontSize: 52, fontWeight: FontWeight.w700, height: 1.05),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        cartao.creditos == 1 ? 'crédito' : 'créditos',
                        style: const TextStyle(color: branco, fontSize: 22),
                      ),
                    ],
                  ),
                  if (outrosCreditos > 0)
                    Text(
                      '+$outrosCreditos em outros cartões',
                      style: TextStyle(color: branco.withValues(alpha: .5), fontSize: 13),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nº do cartão', style: TextStyle(color: branco, fontSize: 11)),
                          Text(
                            cartao.numero,
                            style: const TextStyle(
                              color: branco,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 3,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Tipo', style: TextStyle(color: branco, fontSize: 11)),
                          Text(
                            cartao.tipo.rotulo,
                            style: const TextStyle(color: branco, fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              color: branco.withValues(alpha: .08),
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Toque para usar no ônibus', style: TextStyle(color: branco, fontSize: 13)),
                  SizedBox(width: 6),
                  Icon(Symbols.contactless_rounded, color: branco, size: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cartão bloqueado da aba Cartão para quem usa sem login.
class CartaoIndisponivel extends StatelessWidget {
  const CartaoIndisponivel({super.key, required this.aoEntrar});

  final VoidCallback aoEntrar;

  @override
  Widget build(BuildContext context) {
    const vinho = Color(0xFF9E1B13);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFE2A19B),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Londrina(),
                const SizedBox(height: 26),
                const Row(
                  children: [
                    Icon(Symbols.error_rounded, color: vinho, size: 24),
                    SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        'SALDO INDISPONÍVEL',
                        style: TextStyle(color: vinho, fontSize: 21, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    text: 'Você precisa de um ',
                    children: [
                      TextSpan(text: 'login', style: TextStyle(fontWeight: FontWeight.w700)),
                      TextSpan(text: ' para ver seu saldo.'),
                    ],
                  ),
                  style: TextStyle(fontSize: 13, color: Cores.texto),
                ),
                GestureDetector(
                  onTap: aoEntrar,
                  child: Text(
                    'Toque aqui para criar ou entrar numa conta',
                    style: TextStyle(fontSize: 13, color: Cores.texto, decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),
          Container(height: 36, color: Colors.white.withValues(alpha: .1)),
        ],
      ),
    );
  }
}

class _Londrina extends StatelessWidget {
  const _Londrina();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Symbols.auto_awesome_rounded, color: Colors.white, size: 12),
        SizedBox(width: 6),
        Text('LONDRINA', style: TextStyle(color: Colors.white, fontSize: 11, letterSpacing: .5)),
      ],
    );
  }
}
