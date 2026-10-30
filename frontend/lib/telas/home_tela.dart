import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../navegacao.dart';
import '../tema.dart';
import 'cartao/cartao_tela.dart';
import 'inicio/inicio_tela.dart';
import 'linhas/linhas_tela.dart';
import 'perfil/perfil_tela.dart';
import 'pontos/pontos_tela.dart';

/// Casca com a barra de navegação de baixo. Cada aba guarda a própria pilha de telas.
class HomeTela extends StatelessWidget {
  const HomeTela({super.key});

  static const _raizes = <Aba, Widget>{
    Aba.inicio: InicioTela(),
    Aba.pontos: PontosTela(),
    Aba.linhas: LinhasTela(),
    Aba.cartao: CartaoTela(),
    Aba.perfil: PerfilTela(),
  };

  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (context) {
        final aba = abaAtual.value;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (saiu, _) {
            if (saiu) return;
            final pilha = chavesAbas[aba]!.currentState;
            if (pilha != null && pilha.canPop()) {
              pilha.pop();
            } else if (aba != Aba.inicio) {
              irParaAba(Aba.inicio, raiz: false);
            } else {
              SystemNavigator.pop();
            }
          },
          child: Scaffold(
            body: IndexedStack(
              index: aba.index,
              children: [
                for (final a in Aba.values)
                  Navigator(
                    key: chavesAbas[a],
                    onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => _raizes[a]!),
                  ),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: aba.index,
              // Tocar na aba atual volta para a primeira tela dela
              onDestinationSelected: (i) => irParaAba(Aba.values[i], raiz: Aba.values[i] == aba),
              backgroundColor: Cores.superficie,
              indicatorColor: Cores.tealFundo,
              indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              labelTextStyle: WidgetStateProperty.resolveWith(
                (estados) => TextStyle(
                  fontSize: 13,
                  color: estados.contains(WidgetState.selected) ? Cores.teal : Cores.escuro,
                ),
              ),
              destinations: const [
                _Destino(Symbols.home_rounded, 'Início'),
                _Destino(Symbols.location_on_rounded, 'Pontos'),
                _Destino(Symbols.directions_bus_rounded, 'Linhas'),
                _Destino(Symbols.credit_card_rounded, 'Cartão'),
                _Destino(Symbols.person_rounded, 'Perfil'),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Destino extends StatelessWidget {
  const _Destino(this.icone, this.rotulo);

  final IconData icone;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    return NavigationDestination(
      icon: Icon(icone, color: Cores.escuro),
      selectedIcon: Icon(icone, color: Cores.teal, fill: 1),
      label: rotulo,
    );
  }
}
