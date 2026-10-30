import 'dart:convert';

import 'package:http/http.dart' as http;

import '../auth/senha.dart';
import 'api_simulada.dart';

/// Passado com --dart-define=API_URL=... (a task `mise run dev` já faz isso).
const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://localhost:8080');

class ApiErro implements Exception {
  ApiErro(this.mensagem, {this.status});

  final String mensagem;

  /// null quando nem chegou resposta do servidor.
  final int? status;

  @override
  String toString() => mensagem;
}

class Usuario {
  const Usuario({required this.id, required this.nomeCompleto, required this.email, required this.celular});

  factory Usuario.deJson(Map<String, dynamic> json) => Usuario(
        id: json['id'] as int,
        nomeCompleto: json['nomeCompleto'] as String,
        email: json['email'] as String,
        celular: json['celular'] as String,
      );

  final int id;
  final String nomeCompleto;
  final String email;
  final String celular;

  String get primeiroNome => nomeCompleto.trim().split(RegExp(r'\s+')).first;

  Map<String, dynamic> paraJson() => {'id': id, 'nomeCompleto': nomeCompleto, 'email': email, 'celular': celular};
}

class DadosCadastro {
  const DadosCadastro({
    required this.nomeCompleto,
    required this.cpf,
    required this.dataNascimento,
    required this.email,
    required this.senha,
    required this.celular,
    required this.cep,
    required this.endereco,
  });

  final String nomeCompleto;
  final String cpf;
  final DateTime dataNascimento;
  final String email;

  /// Em claro; o hash é feito em [Api.cadastrar].
  final String senha;
  final String celular;
  final String cep;
  final String endereco;
}

class Api {
  Api({http.Client? cliente}) : _clienteInjetado = cliente;

  final http.Client? _clienteInjetado;

  // Criado só na primeira requisição
  late final http.Client _cliente =
      _clienteInjetado ?? (apiSimulada ? criarClienteSimulado() : http.Client());
  static const _tempoLimite = Duration(seconds: 10);

  /// `POST /api/usuario/login` (back da equipe): aceita e-mail, CPF ou celular e devolve o usuário, sem token.
  Future<Usuario> login(String login, String senha) async {
    final json = await _post('/api/usuario/login', {'dadoLogin': login.trim(), 'senha': hashSenha(senha)});
    return Usuario.deJson(json);
  }

  /// `POST /api/usuario/cadastro` recebe a entidade `Usuario` e só devolve `{message, id}`,
  /// então o usuário vem de um login logo em seguida.
  Future<Usuario> cadastrar(DadosCadastro dados) async {
    final nascimento = dados.dataNascimento;
    await _post('/api/usuario/cadastro', {
      'nomeCompleto': dados.nomeCompleto.trim(),
      'cpf': dados.cpf,
      'dataNascimento': '${nascimento.year.toString().padLeft(4, '0')}-'
          '${nascimento.month.toString().padLeft(2, '0')}-'
          '${nascimento.day.toString().padLeft(2, '0')}',
      'email': dados.email.trim(),
      'senhaHash': hashSenha(dados.senha),
      'celular': dados.celular,
      'cep': dados.cep,
      'endereco': dados.endereco.trim(),
    });
    return login(dados.email, dados.senha);
  }

  Future<Map<String, dynamic>> _post(String caminho, Map<String, dynamic> corpo) {
    return _enviar(() => _cliente.post(
          Uri.parse('$apiUrl$caminho'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(corpo),
        ));
  }

  Future<Map<String, dynamic>> _enviar(Future<http.Response> Function() requisicao) async {
    final http.Response resposta;
    try {
      resposta = await requisicao().timeout(_tempoLimite);
    } on Exception {
      throw ApiErro('Não foi possível conectar ao servidor');
    }

    // O Spring não manda charset no Content-Type, e o http assumiria latin1
    Map<String, dynamic> corpo;
    try {
      corpo = jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
    } on FormatException {
      corpo = {};
    }

    if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
      return corpo;
    }
    final mensagem = corpo['message'] as String? ?? 'Erro no servidor (${resposta.statusCode})';
    throw ApiErro(mensagem, status: resposta.statusCode);
  }
}
