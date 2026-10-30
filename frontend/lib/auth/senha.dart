import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Se o back passar a validar a senha por conta própria, o sal precisa ser o mesmo nos dois lados.
/// Mudar este valor invalida todas as senhas já cadastradas.
const _salApp = 'mobicode:v1:';

/// O que o app envia no lugar da senha: SHA-256(sal + senha) em hex.
///
/// A senha em claro nunca sai do aparelho; o backend aplica BCrypt sobre este hash.
/// Não substitui HTTPS: sem TLS, quem capturar o hash consegue logar com ele.
String hashSenha(String senha) => sha256.convert(utf8.encode('$_salApp$senha')).toString();
