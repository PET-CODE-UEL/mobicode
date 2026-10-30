import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../dados/modelos.dart';
import '../../dados/validacao.dart';
import '../../widgets/campo.dart';
import '../../widgets/componentes.dart';
import '../perfil/editar_informacoes_tela.dart';

/// Dados do responsável, pedidos quando quem se cadastra tem menos de 18 anos (fazer-cadastro-5).
class ResponsavelTela extends StatefulWidget {
  const ResponsavelTela({super.key});

  @override
  State<ResponsavelTela> createState() => _ResponsavelTelaState();
}

class _ResponsavelTelaState extends State<ResponsavelTela> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _cpf = TextEditingController();
  final _email = TextEditingController();
  final _celular = TextEditingController();
  DateTime? _nascimento;

  @override
  void dispose() {
    for (final c in [_nome, _cpf, _email, _celular]) {
      c.dispose();
    }
    super.dispose();
  }

  void _finalizar() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(
      Responsavel(
        nomeCompleto: _nome.text.trim(),
        cpf: _cpf.text,
        nascimento: _nascimento!,
        telefone: _celular.text,
        email: _email.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const espaco = SizedBox(height: 18);
    final digitos = FilteringTextInputFormatter.digitsOnly;
    return Scaffold(
      appBar: const Cabecalho('Fazer Cadastro'),
      body: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          children: [
            CaixaFormulario(
              titulo: 'DADOS DO RESPONSÁVEL',
              children: [
                Campo(
                  rotulo: 'Nome Completo',
                  dica: 'Nome e Sobrenomes',
                  controller: _nome,
                  validator: (v) => (v ?? '').trim().isEmpty ? 'Informe o nome do responsável' : null,
                ),
                espaco,
                Campo(
                  rotulo: 'CPF (sem ponto ou traço)',
                  dica: '12345678900',
                  controller: _cpf,
                  teclado: TextInputType.number,
                  formatadores: [digitos, LengthLimitingTextInputFormatter(11)],
                  validator: (v) => cpfValido(v ?? '') ? null : 'CPF inválido',
                ),
                espaco,
                CampoData(
                  rotulo: 'Data de Nascimento',
                  valor: _nascimento,
                  aoMudar: (d) => setState(() => _nascimento = d),
                ),
                if (_nascimento != null && idade(_nascimento!) < 18)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: MensagemErro('O responsável precisa ter 18 anos ou mais'),
                  ),
                espaco,
                Campo(
                  rotulo: 'Email',
                  dica: 'exemplo@email.com',
                  controller: _email,
                  teclado: TextInputType.emailAddress,
                  validator: (v) =>
                      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim()) ? null : 'Email inválido',
                ),
                espaco,
                Campo(
                  rotulo: 'DDD+Celular (sem traços)',
                  dica: 'Seu número',
                  controller: _celular,
                  teclado: TextInputType.phone,
                  formatadores: [digitos, LengthLimitingTextInputFormatter(11)],
                  validator: (v) => (v ?? '').length != 11 ? 'Informe DDD + 9 números' : null,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Botao(
              'FINALIZAR CADASTRO',
              iconeFinal: Symbols.chevron_right_rounded,
              aoTocar: _nascimento != null && idade(_nascimento!) < 18 ? null : _finalizar,
            ),
          ],
        ),
      ),
    );
  }
}
