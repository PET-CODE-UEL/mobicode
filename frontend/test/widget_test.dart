import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobicode/api/api.dart';
import 'package:mobicode/api/api_simulada.dart';
import 'package:mobicode/auth/senha.dart';
import 'package:mobicode/auth/sessao.dart';
import 'package:mobicode/main.dart';
import 'package:mobicode/dados/conta.dart';
import 'package:mobicode/dados/validacao.dart';
import 'package:mobicode/tema.dart';
import 'package:mobicode/telas/cadastro_tela.dart';

/// Tela de celular: o padrão do teste é 800x600, e o login não cabe na altura.
void _telaDeCelular(WidgetTester tester) {
  tester.view.physicalSize = const Size(395, 850);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('sem sessão salva abre o login e valida campos vazios', (tester) async {
    _telaDeCelular(tester);
    await sessao.restaurar();
    await tester.pumpWidget(const MobicodeApp());
    await tester.pumpAndSettle();

    expect(find.text('Email, CPF ou celular'), findsOneWidget);
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('Informe email, CPF ou celular'), findsOneWidget);
    expect(find.text('Informe a senha'), findsOneWidget);
  });

  testWidgets('"Usar sem login" leva para a home como visitante', (tester) async {
    _telaDeCelular(tester);
    await sessao.restaurar();
    await tester.pumpWidget(const MobicodeApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Usar sem login'));
    await tester.pumpAndSettle();
    expect(find.text('Olá!'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('modo escuro troca as cores sem sair da tela do perfil', (tester) async {
    _telaDeCelular(tester);
    addTearDown(() => conta.modoEscuro.value = false);
    await sessao.restaurar();
    await tester.pumpWidget(const MobicodeApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Usar sem login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    Color? fundo() => tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor ??
        Theme.of(tester.element(find.byType(Scaffold).first)).scaffoldBackgroundColor;
    final claro = fundo();
    expect(claro, const Color(0xFFF2F7F7));

    // o interruptor só aparece logado; aqui exercita o mesmo caminho dele
    conta.modoEscuro.value = true;
    reconstruirTudo();
    await tester.pumpAndSettle();
    expect(conta.modoEscuro.value, isTrue);
    expect(fundo(), Cores.fundo);
    expect(fundo(), isNot(claro));
    expect(find.text('Visitante'), findsOneWidget);
  });

  testWidgets('erro do cadastro some ao corrigir o campo', (tester) async {
    _telaDeCelular(tester);
    await tester.pumpWidget(const MaterialApp(home: CadastroTela()));

    await tester.ensureVisible(find.text('CONTINUAR'));
    await tester.tap(find.text('CONTINUAR'));
    await tester.pump();
    expect(find.text('Informe o nome completo'), findsOneWidget);

    final nome = find.widgetWithText(TextFormField, 'Fulano de Tal e Silva');
    await tester.ensureVisible(nome);
    await tester.enterText(nome, 'Ana');
    await tester.pump();
    expect(find.text('Informe o nome completo'), findsNothing);
    // os outros campos continuam acusando erro
    expect(find.text('CPF inválido'), findsOneWidget);
  });

  test('hash da senha bate com o do seed do backend', () {
    // printf 'mobicode:v1:mobpet26' | sha256sum, o mesmo que SeedDev.hashDoApp gera no Java
    expect(hashSenha('mobpet26'), '1bc9fddcc353ca1eb9dfa7859c0755116e0749bdb5d43785ceffc18fa6777e06');
  });

  test('CPF com dígito verificador', () {
    expect(cpfValido('00000000191'), isTrue);
    expect(cpfValido('52998224725'), isTrue);
    expect(cpfValido('52998224726'), isFalse);
    expect(cpfValido('11111111111'), isFalse);
    expect(cpfValido('123'), isFalse);
  });

  test('API simulada segue o contrato do back: login, cadastro e duplicidade', () async {
    final api = Api(cliente: criarClienteSimulado());
    expect((await api.login('00000000191', 'mobpet26')).email, 'petcode@mobicode.dev');
    await expectLater(api.login('petcode@mobicode.dev', 'errada'), throwsA(isA<ApiErro>()));

    final dados = DadosCadastro(
      nomeCompleto: 'Ana Souza',
      cpf: '52998224725',
      dataNascimento: DateTime(2000, 5, 17),
      email: 'ana@exemplo.com',
      senha: 'segredo123',
      celular: '43988887777',
      cep: '86000000',
      endereco: 'Rua A, 1',
    );
    expect((await api.cadastrar(dados)).primeiroNome, 'Ana');
    await expectLater(api.cadastrar(dados), throwsA(isA<ApiErro>()));
  });
}
