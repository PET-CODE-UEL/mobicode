import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:signals/signals_flutter.dart';

import '../api/api.dart';

enum EstadoSessao { carregando, deslogado, visitante, logado }

final sessao = Sessao(Api());

class Sessao {
  Sessao(this.api);

  final Api api;
  final estado = signal(EstadoSessao.carregando);
  final usuario = signal<Usuario?>(null);

  static const _chaveUsuario = 'sessao.usuario';

  /// O back da equipe não emite token nem tem `/me`: a sessão é só o usuário salvo no aparelho.
  Future<void> restaurar() async {
    final prefs = await SharedPreferences.getInstance();
    final salvo = prefs.getString(_chaveUsuario);
    if (salvo == null) {
      estado.value = EstadoSessao.deslogado;
      return;
    }

    batch(() {
      usuario.value = Usuario.deJson(jsonDecode(salvo) as Map<String, dynamic>);
      estado.value = EstadoSessao.logado;
    });
  }

  Future<void> entrar(String login, String senha) async {
    await _abrir(await api.login(login, senha));
  }

  Future<void> cadastrar(DadosCadastro dados) async {
    await _abrir(await api.cadastrar(dados));
  }

  void usarSemLogin() => estado.value = EstadoSessao.visitante;

  Future<void> sair() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chaveUsuario);
    batch(() {
      usuario.value = null;
      estado.value = EstadoSessao.deslogado;
    });
  }

  Future<void> _abrir(Usuario logado) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chaveUsuario, jsonEncode(logado.paraJson()));
    batch(() {
      usuario.value = logado;
      estado.value = EstadoSessao.logado;
    });
  }
}
