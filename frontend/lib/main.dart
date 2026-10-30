import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:signals/signals_flutter.dart';

import 'auth/sessao.dart';
import 'dados/conta.dart';
import 'dados/relogio.dart';
import 'tema.dart';
import 'telas/home_tela.dart';
import 'telas/login_tela.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  sincronizarContaComSessao();
  iniciarRelogio();
  sessao.restaurar();
  runApp(const MobicodeApp());
}

class MobicodeApp extends StatelessWidget {
  const MobicodeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (context) {
        final semAnimacao = conta.reduzirAnimacoes.value;
        return MaterialApp(
          title: 'MOBIcode',
          debugShowCheckedModeBanner: false,
          theme: temaMobicode(semAnimacao: semAnimacao),
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // No desktop e no navegador a janela é larga; o layout é de celular
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: semAnimacao),
            child: ColoredBox(
              color: Cores.fundo,
              child: Center(
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: child),
              ),
            ),
          ),
          home: SignalBuilder(
            builder: (context) => switch (sessao.estado.value) {
              EstadoSessao.carregando => const TelaAbertura(),
              EstadoSessao.deslogado => const LoginTela(),
              EstadoSessao.visitante || EstadoSessao.logado => const HomeTela(),
            },
          ),
        );
      },
    );
  }
}
