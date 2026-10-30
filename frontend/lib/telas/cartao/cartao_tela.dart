import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../auth/sessao.dart';
import '../../dados/conta.dart';
import '../../dados/formatos.dart';
import '../../navegacao.dart';
import '../../tema.dart';
import '../../widgets/cartao_transporte.dart';
import '../../widgets/componentes.dart';
import '../passe/passe_inicio_tela.dart';
import 'historico_tela.dart';
import 'recarga_tela.dart';
import 'uso_cartao_tela.dart';

/// Aba Cartão (aba-cartão e aba-cartão-sem-login).
class CartaoTela extends StatelessWidget {
  const CartaoTela({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Cabecalho('Cartão Transporte'),
      body: SignalBuilder(
        builder: (context) {
          final perfil = conta.perfil.value;
          final cartoes = conta.cartoes.value;
          final logado = perfil != null;
          final principal = cartoes.firstOrNull;
          return ListView(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
            children: [
              if (logado && principal != null)
                CarrosselCartoes(cartoes: cartoes, aoUsar: (c) => usarCartao(context, c))
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: CartaoIndisponivel(aoEntrar: sessao.sair),
                ),
              const SizedBox(height: 18),
              Botao(
                'Recarga de créditos',
                cor: Cores.teal,
                icone: Symbols.monetization_on_rounded,
                tamanhoFonte: 19,
                aoTocar: logado ? () => abrirTelaCheia(context, const RecargaTela()) : null,
              ),
              const SizedBox(height: 12),
              BotaoContorno(
                'Histórico de compras',
                icone: Symbols.history_rounded,
                iconeFinal: Symbols.chevron_right_rounded,
                aoTocar: logado ? () => abrir(context, const HistoricoTela()) : null,
              ),
              const SizedBox(height: 24),
              const Text('Dados do cartão', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              if (logado && principal != null)
                Caixa(
                  divisorias: false,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                  children: [
                    _Dado('Nome', perfil.nomeCompleto),
                    _Dado('CPF', perfil.cpf.isEmpty ? 'Não informado' : cpf(perfil.cpf)),
                    for (final c in cartoes) _Dado('Cartão ${c.tipo.rotulo}', c.numero),
                  ],
                )
              else
                const Vazio('Dados indisponíveis'),
              if (logado) ...[
                const SizedBox(height: 20),
                BotaoContorno(
                  'Solicitar/renovar passe estudantil',
                  icone: Symbols.edit_document_rounded,
                  iconeFinal: Symbols.chevron_right_rounded,
                  tamanhoFonte: 17,
                  aoTocar: () => abrirPasse(context),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Dado extends StatelessWidget {
  const _Dado(this.rotulo, this.valor);

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotulo, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Cores.escuro)),
          Text(valor, style: TextStyle(fontSize: 16, color: Cores.placeholder)),
        ],
      ),
    );
  }
}
