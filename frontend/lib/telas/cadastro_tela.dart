import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../api/api.dart';
import '../auth/sessao.dart';
import '../dados/conta.dart';
import '../dados/modelos.dart';
import '../dados/validacao.dart';
import '../tema.dart';
import '../widgets/campo.dart';
import '../widgets/componentes.dart';
import 'cadastro/responsavel_tela.dart';
import 'cadastro/verificacao_tela.dart';

/// Formulário de cadastro (fazer-cadastro-4). Depois dele vêm o responsável, se for menor de
/// idade, e a confirmação por código, que é simulada. A conta só é criada no backend no fim.
class CadastroTela extends StatefulWidget {
  const CadastroTela({super.key});

  @override
  State<CadastroTela> createState() => _CadastroTelaState();
}

class _CadastroTelaState extends State<CadastroTela> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _cpf = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmar = TextEditingController();
  final _celular = TextEditingController();
  final _cep = TextEditingController();
  final _endereco = TextEditingController();
  DateTime? _nascimento;
  var _enviando = false;
  String? _erro;

  static final _soDigitos = FilteringTextInputFormatter.digitsOnly;

  @override
  void dispose() {
    for (final c in [_nome, _cpf, _email, _senha, _confirmar, _celular, _cep, _endereco]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _continuar() async {
    if (_enviando || !_form.currentState!.validate()) return;
    setState(() => _erro = null);

    Responsavel? responsavel;
    if (idade(_nascimento!) < 18) {
      final seguir = await mostrarPopup(
        context,
        titulo: 'Menores de 18 anos precisam de um responsável para fazer o cadastro',
        texto: 'Toque em "continuar" para preencher os dados dos pais ou responsável',
        acao: 'CONTINUAR',
        corAcao: Cores.escuro,
        iconeAcao: Symbols.chevron_right_rounded,
      );
      if (!seguir || !mounted) return;
      responsavel = await Navigator.of(context).push<Responsavel>(
        MaterialPageRoute(builder: (_) => const ResponsavelTela()),
      );
      if (responsavel == null || !mounted) return;
    }

    final confirmado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => VerificacaoTela(email: _email.text.trim(), celular: _celular.text)),
    );
    if (confirmado != true || !mounted) return;

    setState(() => _enviando = true);
    try {
      await sessao.cadastrar(DadosCadastro(
        nomeCompleto: _nome.text,
        cpf: _cpf.text,
        dataNascimento: _nascimento!,
        email: _email.text,
        senha: _senha.text,
        celular: _celular.text,
        cep: _cep.text,
        endereco: _endereco.text,
      ));
      // A API ainda não devolve esses dados; a conta simulada guarda o que foi digitado
      conta.perfil.value = conta.perfil.value?.copiar(
        cpf: _cpf.text,
        nascimento: _nascimento,
        cep: _cep.text,
        endereco: _endereco.text.trim(),
      );
      conta.responsavel.value = responsavel;
      if (!mounted) return;
      await showDialog<void>(context: context, barrierDismissible: false, builder: (_) => const _PopupSucesso());
      // A sessão já trocou a raiz para a home; falta tirar o cadastro de cima
      if (mounted) Navigator.of(context).popUntil((rota) => rota.isFirst);
    } on ApiErro catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const espaco = SizedBox(height: 20);
    return Scaffold(
      appBar: const Cabecalho('Fazer Cadastro'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(25, 18, 25, 32),
          child: Form(
            key: _form,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 20, 14, 20),
                  decoration: BoxDecoration(
                    color: Cores.superficie,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Cores.borda),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Campo(
                        rotulo: 'Nome Completo',
                        dica: 'Fulano de Tal e Silva',
                        controller: _nome,
                        acao: TextInputAction.next,
                        autofill: const [AutofillHints.name],
                        validator: (v) {
                          final nome = (v ?? '').trim();
                          if (nome.isEmpty) return 'Informe o nome completo';
                          if (nome.length > 120) return 'Máximo de 120 caracteres';
                          return null;
                        },
                      ),
                      espaco,
                      Campo(
                        rotulo: 'CPF (sem ponto ou traço)',
                        dica: '12345678900',
                        controller: _cpf,
                        teclado: TextInputType.number,
                        formatadores: [_soDigitos, LengthLimitingTextInputFormatter(11)],
                        acao: TextInputAction.next,
                        validator: (v) => cpfValido(v ?? '') ? null : 'CPF inválido',
                      ),
                      espaco,
                      CampoData(
                        rotulo: 'Data de Nascimento',
                        valor: _nascimento,
                        aoMudar: (d) => setState(() => _nascimento = d),
                      ),
                      espaco,
                      Campo(
                        rotulo: 'Email',
                        dica: 'fulano@email.com',
                        controller: _email,
                        teclado: TextInputType.emailAddress,
                        acao: TextInputAction.next,
                        autofill: const [AutofillHints.email],
                        validator: (v) {
                          final email = (v ?? '').trim();
                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) return 'Email inválido';
                          if (email.length > 160) return 'Máximo de 160 caracteres';
                          return null;
                        },
                      ),
                      espaco,
                      CampoSenha(
                        rotulo: 'Senha (mínimo de 6 dígitos)',
                        ajuda: 'Toque no olho para mostrar sua senha',
                        controller: _senha,
                        acao: TextInputAction.next,
                        autofill: const [AutofillHints.newPassword],
                        validator: (v) => (v ?? '').length < 6 ? 'A senha precisa de pelo menos 6 caracteres' : null,
                      ),
                      espaco,
                      CampoSenha(
                        rotulo: 'Confirmar senha',
                        dica: 'Repita sua senha',
                        ajuda: 'Toque no olho para mostrar sua senha',
                        controller: _confirmar,
                        acao: TextInputAction.next,
                        validator: (v) => v != _senha.text ? 'As senhas não conferem' : null,
                      ),
                      espaco,
                      Campo(
                        rotulo: 'DDD+Celular (sem traços)',
                        dica: 'Seu número',
                        controller: _celular,
                        teclado: TextInputType.phone,
                        formatadores: [_soDigitos, LengthLimitingTextInputFormatter(11)],
                        acao: TextInputAction.next,
                        autofill: const [AutofillHints.telephoneNumberNational],
                        validator: (v) => (v ?? '').length != 11 ? 'Informe DDD + 9 números' : null,
                      ),
                      espaco,
                      Campo(
                        rotulo: 'CEP (sem ponto ou traço)',
                        dica: 'Seu CEP',
                        controller: _cep,
                        teclado: TextInputType.number,
                        formatadores: [_soDigitos, LengthLimitingTextInputFormatter(8)],
                        acao: TextInputAction.next,
                        autofill: const [AutofillHints.postalCode],
                        validator: (v) => (v ?? '').length != 8 ? 'CEP deve ter 8 números' : null,
                      ),
                      espaco,
                      Campo(
                        rotulo: 'Endereço',
                        rotuloExtra: '(Rua, nº, bairro, complementos)',
                        dica: 'Av. Paraná',
                        controller: _endereco,
                        acao: TextInputAction.done,
                        aoEnviar: (_) => _continuar(),
                        autofill: const [AutofillHints.fullStreetAddress],
                        validator: (v) {
                          final endereco = (v ?? '').trim();
                          if (endereco.isEmpty) return 'Informe o endereço';
                          if (endereco.length > 200) return 'Máximo de 200 caracteres';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                if (_erro != null) ...[const SizedBox(height: 16), MensagemErro(_erro!)],
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _enviando ? null : _continuar,
                  style: FilledButton.styleFrom(
                    backgroundColor: Cores.escuro,
                    foregroundColor: textoSobre(Cores.escuro),
                    disabledBackgroundColor: Cores.escuro.withValues(alpha: .6),
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 2,
                    textStyle: const TextStyle(fontFamily: 'Figtree', fontSize: 18),
                  ),
                  child: _enviando
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Stack(
                          alignment: Alignment.center,
                          children: [
                            Text('CONTINUAR'),
                            Align(alignment: Alignment.centerRight, child: Icon(Symbols.chevron_right_rounded)),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PopupSucesso extends StatelessWidget {
  const _PopupSucesso();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Cores.fundo,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Cadastro feito com sucesso!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Cores.texto),
            ),
            const SizedBox(height: 10),
            const Text(
              'Toque no botão abaixo para ir para a página inicial do aplicativo',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w300),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: Cores.laranja,
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                textStyle: const TextStyle(fontFamily: 'Figtree', fontSize: 16),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Text('Ir para página inicial'), SizedBox(width: 6), Icon(Symbols.chevron_right_rounded, size: 20)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
