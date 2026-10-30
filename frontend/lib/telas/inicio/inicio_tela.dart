import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../auth/sessao.dart';
import '../../dados/conta.dart';
import '../../dados/modelos.dart';
import '../../dados/rede.dart';
import '../../navegacao.dart';
import '../../tema.dart';
import '../../widgets/cartao_transporte.dart';
import '../../widgets/componentes.dart';
import '../cartao/recarga_tela.dart';
import '../cartao/uso_cartao_tela.dart';
import '../linhas/linhas_tela.dart';
import '../perfil/ajuda.dart';
import '../perfil/locais_salvos_tela.dart';
import '../pontos/pontos_tela.dart';
import '../rota/buscar_rota_tela.dart';

class InicioTela extends StatefulWidget {
  const InicioTela({super.key});

  @override
  State<InicioTela> createState() => _InicioTelaState();
}

class _InicioTelaState extends State<InicioTela> {
  var _todasAsLinhas = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SignalBuilder(
          builder: (context) {
            final perfil = conta.perfil.value;
            final ocultos = conta.ocultosHome.value;
            return ListView(
              padding: const EdgeInsets.fromLTRB(11, 36, 11, 24),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          perfil == null ? 'Olá!' : 'Olá, ${perfil.primeiroNome}',
                          style: TextStyle(fontSize: 24, color: Cores.texto),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Ajuda',
                        onPressed: () => mostrarPerguntasFrequentes(context),
                        icon: Icon(Symbols.help_rounded, color: Cores.teal, size: 28),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const _BuscaRota(),
                for (final bloco in conta.ordemHome.value)
                  if (!ocultos.contains(bloco)) ...[
                    const SizedBox(height: 24),
                    switch (bloco) {
                      BlocoHome.cartao => const _BlocoCartao(),
                      BlocoHome.linhas => _BlocoLinhas(
                          todas: _todasAsLinhas,
                          aoAlternar: () => setState(() => _todasAsLinhas = !_todasAsLinhas),
                        ),
                      BlocoHome.pontos => const _BlocoPontos(),
                    },
                  ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BuscaRota extends StatelessWidget {
  const _BuscaRota();

  void _atalho(BuildContext context, RotuloLocal rotulo) {
    final local = conta.local(rotulo);
    if (local == null) {
      avisar(context, sessao.usuario.value == null ? 'Entre na sua conta para salvar locais' : 'Cadastre esse local em Perfil > Locais salvos');
      return;
    }
    abrirTelaCheia(context, BuscarRotaTela(destino: local));
  }

  @override
  Widget build(BuildContext context) {
    Widget atalho(IconData icone, String texto, VoidCallback aoTocar, {bool destaque = false}) {
      return Expanded(
        child: Material(
          color: destaque ? Cores.teal : Cores.superficie,
          child: InkWell(
            onTap: aoTocar,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icone, size: 20, color: destaque ? Colors.white : Cores.teal),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      texto,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, color: destaque ? Colors.white : Cores.texto),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Cores.borda),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => abrirTelaCheia(context, const BuscarRotaTela()),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              child: Row(
                children: [
                  Icon(Symbols.search_rounded, color: Cores.escuro),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Para onde você vai?',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 18, color: Cores.texto),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: Cores.borda),
          IntrinsicHeight(
            child: Row(
              children: [
                atalho(Symbols.house_rounded, 'Casa', () => _atalho(context, RotuloLocal.casa)),
                VerticalDivider(width: 1, color: Cores.borda),
                atalho(Symbols.business_center_rounded, 'Trabalho', () => _atalho(context, RotuloLocal.trabalho)),
                atalho(
                  Symbols.star_rounded,
                  'Locais salvos',
                  () => sessao.usuario.value == null
                      ? avisar(context, 'Entre na sua conta para salvar locais')
                      : abrir(context, const LocaisSalvosTela()),
                  destaque: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BlocoCartao extends StatelessWidget {
  const _BlocoCartao();

  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (context) {
        final cartoes = conta.cartoes.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TituloSecao('Cartão Transporte', icone: Symbols.credit_card_rounded),
            if (cartoes.isEmpty)
              const Vazio('Entre na sua conta para ver seu cartão', acao: ('Entrar', _entrar))
            else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: CarrosselCartoes(cartoes: cartoes, aoUsar: (c) => usarCartao(context, c)),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: BotaoContorno(
                      'Ver Cartões',
                      icone: Symbols.credit_card_rounded,
                      tamanhoFonte: 14,
                      altura: 42,
                      aoTocar: () => irParaAba(Aba.cartao),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Botao(
                      'Recarga de créditos',
                      cor: Cores.teal,
                      icone: Symbols.monetization_on_rounded,
                      tamanhoFonte: 14,
                      altura: 42,
                      aoTocar: () => abrirTelaCheia(context, const RecargaTela()),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

void _entrar() => sessao.sair();

class _BlocoLinhas extends StatelessWidget {
  const _BlocoLinhas({required this.todas, required this.aoAlternar});

  final bool todas;
  final VoidCallback aoAlternar;

  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (context) {
        final salvas = [for (final c in conta.linhasSalvas.value) linha(c)];
        final visiveis = todas ? salvas : salvas.take(3).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TituloSecao('Linhas salvas', icone: Symbols.directions_bus_rounded),
            if (salvas.isEmpty)
              Vazio(
                sessao.usuario.value == null ? 'Entre na sua conta para salvar linhas' : 'Nenhuma linha salva ainda',
                acao: sessao.usuario.value == null ? null : ('Ver linhas', () => irParaAba(Aba.linhas)),
              )
            else
              Caixa(
                children: [
                  for (final l in visiveis) ItemLinha(l),
                  if (salvas.length > 3) LinkAcao(todas ? 'Ver menos' : 'Ver mais', aoTocar: aoAlternar),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _BlocoPontos extends StatelessWidget {
  const _BlocoPontos();

  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (context) {
        final salvos = [for (final id in conta.pontosSalvos.value) ponto(id)];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TituloSecao('Pontos salvos', icone: Symbols.location_on_rounded),
            if (salvos.isEmpty)
              Vazio(
                sessao.usuario.value == null ? 'Entre na sua conta para salvar pontos' : 'Nenhum ponto salvo ainda',
                acao: sessao.usuario.value == null ? null : ('Ver pontos', () => irParaAba(Aba.pontos)),
              )
            else
              Caixa(
                children: [
                  for (final p in salvos) ItemPonto(p),
                  LinkAcao('Ver todos os pontos', aoTocar: () => irParaAba(Aba.pontos)),
                ],
              ),
          ],
        );
      },
    );
  }
}
