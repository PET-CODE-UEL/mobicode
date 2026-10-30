import 'package:flutter/material.dart';

import 'dados/conta.dart';

/// Cores do protótipo "Mobi Code FINAL" no Figma. O Figma só desenha o claro, a paleta escura
/// é nossa. Cada cor lê [conta.modoEscuro], então nenhuma pode ser `const`.
abstract final class Cores {
  static bool get _d => conta.modoEscuro.value;

  static Color get fundo => _d ? const Color(0xFF0F1A1B) : const Color(0xFFF2F7F7);
  /// Cartões, folhas e campos, o que no claro é branco.
  static Color get superficie => _d ? const Color(0xFF182426) : Colors.white;
  static Color get teal => const Color(0xFF03A3B2);
  static Color get tealClaro => const Color(0xFF17BECD);
  static Color get tealEscuro => _d ? const Color(0xFF5FD3DD) : const Color(0xFF08767E);
  static Color get tealFundo => _d ? const Color(0xFF14383C) : const Color(0xFFDFF7F7);
  static Color get laranja => const Color(0xFFEE701A);
  static Color get escuro => _d ? const Color(0xFFE3EEEE) : const Color(0xFF203C40);
  static Color get texto => _d ? const Color(0xFFE6EFEF) : const Color(0xFF132626);
  static Color get textoSecundario => _d ? const Color(0xFFA3B8BA) : const Color(0xFF4C6466);
  static Color get placeholder => _d ? const Color(0xFF7C8E90) : const Color(0xFF95A4A6);
  static Color get borda => _d ? const Color(0xFF2F4346) : const Color(0xFFCDD8D8);
  static Color get verde => _d ? const Color(0xFF66BB6A) : const Color(0xFF2E7D32);
  static Color get verdeFundo => _d ? const Color(0xFF1B3A1F) : const Color(0xFFC8E6C9);
  static Color get erroFundo => _d ? const Color(0xFF3A1B1C) : const Color(0xFFFFF5F5);
  static Color get cabecalhoTabela => _d ? const Color(0xFF21353A) : const Color(0xFFE6EBED);
  static Color get erro => _d ? const Color(0xFFFF6B6D) : const Color(0xFFC7191C);
}

/// Branco ou escuro, o que ler melhor em cima de [fundo].
Color textoSobre(Color fundo) => fundo.computeLuminance() > .5 ? const Color(0xFF132626) : Colors.white;

/// As cores de [Cores] não passam pelo `Theme`, então widgets que não mudaram (`const` ou
/// mantidos pelo pai) não reconstruiriam sozinhos. Isto marca a árvore inteira, sem perder as telas abertas.
void reconstruirTudo() {
  void marcar(Element e) {
    e.markNeedsBuild();
    e.visitChildren(marcar);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(marcar);
}

/// O Figma desenha a tela com 791 px de largura, o dobro dos 395 lógicos do celular.
/// Por isso as medidas aqui são a metade das do protótipo.
ThemeData temaMobicode({bool semAnimacao = false}) {
  final esquema = ColorScheme.fromSeed(
    seedColor: Cores.teal,
    brightness: conta.modoEscuro.value ? Brightness.dark : Brightness.light,
  ).copyWith(
    primary: Cores.teal,
    onPrimary: Colors.white,
    secondary: Cores.laranja,
    error: Cores.erro,
    surface: Cores.superficie,
  );

  final sublinhado = UnderlineInputBorder(borderSide: BorderSide(color: Cores.textoSecundario));

  return ThemeData(
    brightness: esquema.brightness,
    colorScheme: esquema,
    scaffoldBackgroundColor: Cores.fundo,
    fontFamily: 'Figtree',
    textTheme: const TextTheme().apply(bodyColor: Cores.texto, displayColor: Cores.texto),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      contentPadding: const EdgeInsets.fromLTRB(7, 10, 7, 8),
      hintStyle: TextStyle(color: Cores.placeholder, fontWeight: FontWeight.w300, fontSize: 16),
      helperStyle: TextStyle(color: Cores.textoSecundario, fontSize: 11),
      errorStyle: TextStyle(color: Cores.erro, fontSize: 12),
      border: sublinhado,
      enabledBorder: sublinhado,
      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Cores.teal, width: 2)),
      errorBorder: UnderlineInputBorder(borderSide: BorderSide(color: Cores.erro)),
      focusedErrorBorder: UnderlineInputBorder(borderSide: BorderSide(color: Cores.erro, width: 2)),
      suffixIconColor: Cores.teal,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    pageTransitionsTheme: semAnimacao
        ? PageTransitionsTheme(builders: {for (final p in TargetPlatform.values) p: const _SemTransicao()})
        : const PageTransitionsTheme(),
  );
}

/// Troca de tela sem animação, para a preferência "Diminuir animações".
class _SemTransicao extends PageTransitionsBuilder {
  const _SemTransicao();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      child;
}
