import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../api/api.dart';
import '../../auth/sessao.dart';
import '../../dados/conta.dart';
import '../../tema.dart';
import '../../widgets/campo.dart';
import '../../widgets/componentes.dart';
import 'editar_informacoes_tela.dart';

/// Mudar senha (editar-informaçoes-2). A senha atual é conferida de verdade pelo login da API;
/// o email de confirmação é simulado, porque o backend ainda não tem troca de senha.
class MudarSenhaTela extends StatefulWidget {
  const MudarSenhaTela({super.key});

  @override
  State<MudarSenhaTela> createState() => _MudarSenhaTelaState();
}

class _MudarSenhaTelaState extends State<MudarSenhaTela> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController(text: conta.perfil.value?.email);
  final _atual = TextEditingController();
  final _nova = TextEditingController();
  final _repetir = TextEditingController();
  var _enviando = false;
  String? _erro;

  @override
  void dispose() {
    _email.dispose();
    _atual.dispose();
    _nova.dispose();
    _repetir.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_enviando || !_form.currentState!.validate()) return;
    final email = conta.perfil.value!.email;
    setState(() {
      _enviando = true;
      _erro = null;
    });
    try {
      await sessao.api.login(email, _atual.text);
    } on ApiErro catch (e) {
      setState(() {
        _enviando = false;
        _erro = e.status == 401 ? 'Senha atual incorreta' : e.mensagem;
      });
      return;
    }
    if (!mounted) return;
    setState(() => _enviando = false);

    final reenviar = await mostrarPopup(
      context,
      titulo: 'Confirmação por email necessária',
      texto: 'Use o link enviado no seu email para confirmar a mudança de senha. '
          'Se não receber, espere alguns minutos ou solicite o reenvio',
      acao: 'Solicitar reenvio',
      voltar: 'Voltar para o perfil',
    );
    if (reenviar && mounted) {
      await showDialog<void>(context: context, builder: (_) => const _PopupReenvio());
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    const espaco = SizedBox(height: 18);
    return Scaffold(
      appBar: const Cabecalho('Editar informações pessoais'),
      body: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          children: [
            CaixaFormulario(
              titulo: 'MUDAR SENHA',
              children: [
                Campo(
                  rotulo: 'E-mail',
                  controller: _email,
                  somenteLeitura: true,
                ),
                espaco,
                CampoSenha(
                  rotulo: 'Senha atual',
                  dica: '',
                  controller: _atual,
                  autofill: const [AutofillHints.password],
                  validator: (v) => (v ?? '').isEmpty ? 'Informe a senha atual' : null,
                ),
                espaco,
                CampoSenha(
                  rotulo: 'Nova senha',
                  dica: 'Mínimo de 6 caracteres',
                  controller: _nova,
                  autofill: const [AutofillHints.newPassword],
                  validator: (v) {
                    if ((v ?? '').length < 6) return 'A senha precisa de pelo menos 6 caracteres';
                    if (v == _atual.text) return 'A nova senha é igual à atual';
                    return null;
                  },
                ),
                espaco,
                CampoSenha(
                  rotulo: 'Repita a nova senha',
                  dica: '',
                  controller: _repetir,
                  validator: (v) => v != _nova.text ? 'As senhas não conferem' : null,
                ),
                if (_erro != null) ...[const SizedBox(height: 14), MensagemErro(_erro!)],
                const SizedBox(height: 20),
                Botao(
                  'Enviar email de confirmação',
                  iconeFinal: Symbols.chevron_right_rounded,
                  carregando: _enviando,
                  tamanhoFonte: 16,
                  aoTocar: _enviar,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Email reenviado", com o botão bloqueado por 30 segundos (reenvio-email).
class _PopupReenvio extends StatefulWidget {
  const _PopupReenvio();

  @override
  State<_PopupReenvio> createState() => _PopupReenvioState();
}

class _PopupReenvioState extends State<_PopupReenvio> {
  var _restante = 30;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_restante == 0) return t.cancel();
      setState(() => _restante--);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Cores.fundo,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Email reenviado',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            const Text(
              'Use o link enviado no seu email para confirmar a mudança de senha.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w300),
            ),
            const SizedBox(height: 20),
            Botao(
              _restante > 0 ? 'Solicitar reenvio (0:${_restante.toString().padLeft(2, '0')})' : 'Solicitar reenvio',
              cor: Cores.laranja,
              altura: 44,
              tamanhoFonte: 16,
              aoTocar: _restante > 0 ? null : () => setState(() => _restante = 30),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(foregroundColor: Cores.tealEscuro),
              child: Text(
                'Voltar para o perfil',
                style: TextStyle(decoration: TextDecoration.underline, decorationColor: Cores.tealEscuro),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
