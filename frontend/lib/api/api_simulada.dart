import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../auth/senha.dart';

/// Faz o papel do back da equipe enquanto ele não roda de ponta a ponta (hoje falta conexão
/// com o banco, regra de segurança e `criadoEm` no cadastro). Segue o contrato dele:
/// `POST /api/usuario/login` e `POST /api/usuario/cadastro`, erros em `{"message": ...}`.
/// Liga com `--dart-define=API_SIMULADA=true` (`mise run dev:sim`). Os dados vivem na memória.
const apiSimulada = bool.fromEnvironment('API_SIMULADA');

http.Client criarClienteSimulado() {
  final usuarios = <Map<String, dynamic>>[
    {
      'id': 1,
      'nomeCompleto': 'Pet Code',
      'cpf': '00000000191',
      'email': 'petcode@mobicode.dev',
      'celular': '43999990000',
      'senhaHash': hashSenha('mobpet26'),
    },
  ];

  http.Response json(int status, Map<String, dynamic> corpo) => http.Response(
        jsonEncode(corpo),
        status,
        headers: {'content-type': 'application/json'},
      );

  return MockClient((req) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final corpo = jsonDecode(req.body) as Map<String, dynamic>;

    if (req.url.path == '/api/usuario/login' && req.method == 'POST') {
      final dado = corpo['dadoLogin'] as String;
      final achado = usuarios.where((u) => u['email'] == dado || u['cpf'] == dado || u['celular'] == dado);
      if (achado.isEmpty || achado.first['senhaHash'] != corpo['senha']) {
        return json(401, {'message': 'Usuário ou senha inválidos.'});
      }
      final u = Map<String, dynamic>.of(achado.first)..remove('senhaHash');
      return json(200, u);
    }

    if (req.url.path == '/api/usuario/cadastro' && req.method == 'POST') {
      if (usuarios.any((u) => u['email'] == corpo['email'])) return json(400, {'message': 'Email já cadastrado.'});
      if (usuarios.any((u) => u['cpf'] == corpo['cpf'])) return json(400, {'message': 'CPF já cadastrado.'});
      if (usuarios.any((u) => u['celular'] == corpo['celular'])) return json(400, {'message': 'Celular já cadastrado.'});
      final id = usuarios.length + 1;
      usuarios.add({...corpo, 'id': id});
      return json(201, {'message': 'Conta criada com sucesso.', 'id': id});
    }

    return json(404, {'message': 'Rota não existe no simulador.'});
  });
}
