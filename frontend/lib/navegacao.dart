import 'package:flutter/material.dart';
import 'package:signals/signals_flutter.dart';

enum Aba { inicio, pontos, linhas, cartao, perfil }

final abaAtual = signal(Aba.inicio);

/// Cada aba tem sua pilha de telas, para a barra de baixo continuar visível nos detalhes.
final chavesAbas = {for (final a in Aba.values) a: GlobalKey<NavigatorState>()};

/// Troca de aba. Com [raiz], a aba volta para a primeira tela.
void irParaAba(Aba aba, {bool raiz = true}) {
  if (raiz) chavesAbas[aba]!.currentState?.popUntil((rota) => rota.isFirst);
  abaAtual.value = aba;
}

/// Abre dentro da aba atual, mantendo a barra de navegação.
Future<T?> abrir<T>(BuildContext context, Widget tela) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => tela));

/// Abre por cima de tudo, sem a barra de navegação (recarga, passe, busca de rota).
Future<T?> abrirTelaCheia<T>(BuildContext context, Widget tela) =>
    Navigator.of(context, rootNavigator: true).push<T>(MaterialPageRoute(builder: (_) => tela));
