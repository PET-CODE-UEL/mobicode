import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../api/api.dart';
import '../auth/sessao.dart';
import '../tema.dart';
import '../widgets/campo.dart';
import 'cadastro_tela.dart';

/// Logo da abertura, centralizado (tela login-3 do protótipo).
class TelaAbertura extends StatelessWidget {
  const TelaAbertura({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Logo()));
  }
}

class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset('assets/logo/mobi-code.svg', height: 66, semanticsLabel: 'MOBIcode'),
        const SizedBox(height: 16),
        SvgPicture.asset('assets/logo/icone.svg', height: 115),
      ],
    );
  }
}

class LoginTela extends StatefulWidget {
  const LoginTela({super.key});

  @override
  State<LoginTela> createState() => _LoginTelaState();
}

class _LoginTelaState extends State<LoginTela> {
  final _form = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _senha = TextEditingController();
  var _enviando = false;
  String? _erro;

  @override
  void dispose() {
    _login.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (_enviando || !_form.currentState!.validate()) return;
    setState(() {
      _enviando = true;
      _erro = null;
    });
    try {
      await sessao.entrar(_login.text, _senha.text);
    } on ApiErro catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, limites) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: limites.maxHeight),
              child: IntrinsicHeight(
                child: Form(
                  key: _form,
                  autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 70),
                        const Logo(),
                        const SizedBox(height: 60),
                        Campo(
                          rotulo: 'Email, CPF ou celular',
                          dica: 'Digite seu login',
                          controller: _login,
                          teclado: TextInputType.emailAddress,
                          acao: TextInputAction.next,
                          autofill: const [AutofillHints.username, AutofillHints.email],
                          validator: (v) => (v ?? '').trim().isEmpty ? 'Informe email, CPF ou celular' : null,
                        ),
                        const SizedBox(height: 22),
                        CampoSenha(
                          rotulo: 'Senha',
                          controller: _senha,
                          acao: TextInputAction.done,
                          aoEnviar: (_) => _entrar(),
                          autofill: const [AutofillHints.password],
                          validator: (v) => (v ?? '').isEmpty ? 'Informe a senha' : null,
                        ),
                        const SizedBox(height: 16),
                        if (_erro != null) MensagemErro(_erro!),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: _enviando ? null : _entrar,
                          style: FilledButton.styleFrom(
                            backgroundColor: Cores.laranja,
                            disabledBackgroundColor: Cores.laranja.withValues(alpha: .6),
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            elevation: 2,
                            textStyle: const TextStyle(fontFamily: 'Figtree', fontSize: 20),
                          ),
                          child: _enviando
                              ? const SizedBox.square(
                                  dimension: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                                )
                              : const Text('Entrar'),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: _enviando ? null : sessao.usarSemLogin,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Cores.texto,
                            minimumSize: const Size.fromHeight(48),
                            side: BorderSide(color: Cores.tealClaro),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            textStyle: const TextStyle(fontFamily: 'Figtree', fontSize: 20),
                          ),
                          child: const Text('Usar sem login'),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '*Algumas funções estarão indisponíveis',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, fontWeight: FontWeight.w300),
                        ),
                        const Spacer(),
                        const SizedBox(height: 40),
                        Text(
                          'Não tem uma conta?',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: Cores.escuro),
                        ),
                        Center(
                          child: TextButton(
                            onPressed: _enviando
                                ? null
                                : () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(builder: (_) => const CadastroTela()),
                                    ),
                            style: TextButton.styleFrom(foregroundColor: Cores.teal),
                            child: Text(
                              'Criar conta',
                              style: TextStyle(
                                fontSize: 18,
                                decoration: TextDecoration.underline,
                                decorationColor: Cores.teal,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
