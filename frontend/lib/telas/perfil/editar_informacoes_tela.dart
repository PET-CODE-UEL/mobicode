import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../dados/conta.dart';
import '../../dados/modelos.dart';
import '../../dados/validacao.dart';
import '../../tema.dart';
import '../../widgets/campo.dart';
import '../../widgets/componentes.dart';

/// Dados do aluno e do responsável (editar-informaçoes). Ainda não há endpoint para gravar,
/// então as mudanças ficam só na conta simulada.
class EditarInformacoesTela extends StatefulWidget {
  const EditarInformacoesTela({super.key});

  @override
  State<EditarInformacoesTela> createState() => _EditarInformacoesTelaState();
}

class _EditarInformacoesTelaState extends State<EditarInformacoesTela> {
  final _form = GlobalKey<FormState>();
  final _perfil = conta.perfil.value!;
  final _resp = conta.responsavel.value;

  late final _nome = TextEditingController(text: _perfil.nomeCompleto);
  late final _cpf = TextEditingController(text: _perfil.cpf);
  late final _rg = TextEditingController(text: _perfil.rg);
  late final _telefone = TextEditingController(text: _perfil.celular);
  late final _cep = TextEditingController(text: _perfil.cep);
  late final _endereco = TextEditingController(text: _perfil.endereco);
  late DateTime? _nascimento = _perfil.nascimento;

  late var _comResponsavel = _resp != null || _perfil.menorDeIdade;
  late final _rNome = TextEditingController(text: _resp?.nomeCompleto);
  late final _rCpf = TextEditingController(text: _resp?.cpf);
  late final _rRg = TextEditingController(text: _resp?.rg);
  late final _rTelefone = TextEditingController(text: _resp?.telefone);
  late DateTime? _rNascimento = _resp?.nascimento;

  @override
  void dispose() {
    for (final c in [_nome, _cpf, _rg, _telefone, _cep, _endereco, _rNome, _rCpf, _rRg, _rTelefone]) {
      c.dispose();
    }
    super.dispose();
  }

  void _salvar() {
    if (!_form.currentState!.validate()) return;
    final menor = _nascimento != null && idade(_nascimento!) < 18;
    if (menor && !_comResponsavel) {
      setState(() => _comResponsavel = true);
      avisar(context, 'Menores de 18 anos precisam de um responsável');
      return;
    }
    conta.perfil.value = _perfil.copiar(
      nomeCompleto: _nome.text.trim(),
      cpf: _cpf.text,
      rg: _rg.text.trim(),
      nascimento: _nascimento,
      celular: _telefone.text,
      cep: _cep.text,
      endereco: _endereco.text.trim(),
    );
    conta.responsavel.value = _comResponsavel
        ? Responsavel(
            nomeCompleto: _rNome.text.trim(),
            cpf: _rCpf.text,
            rg: _rRg.text.trim(),
            nascimento: _rNascimento!,
            telefone: _rTelefone.text,
          )
        : null;
    avisar(context, 'Informações atualizadas');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    const espaco = SizedBox(height: 18);
    final digitos = FilteringTextInputFormatter.digitsOnly;
    return Scaffold(
      appBar: const Cabecalho('Editar informações pessoais'),
      body: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          children: [
            CaixaFormulario(
              titulo: 'DADOS DO ALUNO',
              children: [
                Campo(rotulo: 'Nome Completo', controller: _nome, validator: _obrigatorio('o nome')),
                espaco,
                _DuasColunas(
                  Campo(
                    rotulo: 'CPF',
                    controller: _cpf,
                    teclado: TextInputType.number,
                    formatadores: [digitos, LengthLimitingTextInputFormatter(11)],
                    validator: (v) => cpfValido(v ?? '') ? null : 'CPF inválido',
                  ),
                  Campo(rotulo: 'RG', controller: _rg),
                ),
                espaco,
                CampoData(rotulo: 'Data de Nascimento', valor: _nascimento, aoMudar: (d) => setState(() => _nascimento = d)),
                espaco,
                Campo(
                  rotulo: 'Telefone',
                  controller: _telefone,
                  teclado: TextInputType.phone,
                  formatadores: [digitos, LengthLimitingTextInputFormatter(11)],
                  validator: (v) => (v ?? '').length != 11 ? 'Informe DDD + 9 números' : null,
                ),
                espaco,
                Campo(
                  rotulo: 'CEP',
                  controller: _cep,
                  teclado: TextInputType.number,
                  formatadores: [digitos, LengthLimitingTextInputFormatter(8)],
                  validator: (v) => (v ?? '').length != 8 ? 'CEP deve ter 8 números' : null,
                ),
                espaco,
                Campo(rotulo: 'Endereço', controller: _endereco, validator: _obrigatorio('o endereço')),
              ],
            ),
            const SizedBox(height: 18),
            if (_comResponsavel)
              CaixaFormulario(
                titulo: 'DADOS DO RESPONSÁVEL',
                acao: _perfil.menorDeIdade
                    ? null
                    : IconButton(
                        tooltip: 'Remover responsável',
                        onPressed: () => setState(() => _comResponsavel = false),
                        icon: Icon(Symbols.delete_rounded, color: Cores.textoSecundario),
                      ),
                children: [
                  Campo(rotulo: 'Nome Completo', controller: _rNome, validator: _obrigatorio('o nome')),
                  espaco,
                  _DuasColunas(
                    Campo(
                      rotulo: 'CPF',
                      controller: _rCpf,
                      teclado: TextInputType.number,
                      formatadores: [digitos, LengthLimitingTextInputFormatter(11)],
                      validator: (v) => cpfValido(v ?? '') ? null : 'CPF inválido',
                    ),
                    Campo(rotulo: 'RG', controller: _rRg),
                  ),
                  espaco,
                  CampoData(
                    rotulo: 'Data de Nascimento',
                    valor: _rNascimento,
                    aoMudar: (d) => setState(() => _rNascimento = d),
                  ),
                  espaco,
                  Campo(
                    rotulo: 'Telefone',
                    controller: _rTelefone,
                    teclado: TextInputType.phone,
                    formatadores: [digitos, LengthLimitingTextInputFormatter(11)],
                    validator: (v) => (v ?? '').length != 11 ? 'Informe DDD + 9 números' : null,
                  ),
                ],
              )
            else
              BotaoContorno(
                'Adicionar responsável',
                icone: Symbols.person_add_rounded,
                aoTocar: () => setState(() => _comResponsavel = true),
              ),
            const SizedBox(height: 24),
            Botao('Salvar alterações', iconeFinal: Symbols.chevron_right_rounded, aoTocar: _salvar),
          ],
        ),
      ),
    );
  }
}

FormFieldValidator<String> _obrigatorio(String oque) => (v) => (v ?? '').trim().isEmpty ? 'Informe $oque' : null;

/// Caixa branca com título em caixa alta, dos formulários do perfil e do passe.
class CaixaFormulario extends StatelessWidget {
  const CaixaFormulario({super.key, required this.titulo, required this.children, this.acao});

  final String titulo;
  final List<Widget> children;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    return Caixa(
      divisorias: false,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 22),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(titulo, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Cores.escuro)),
            ),
            ?acao,
          ],
        ),
        const SizedBox(height: 14),
        ...children,
      ],
    );
  }
}

class _DuasColunas extends StatelessWidget {
  const _DuasColunas(this.esquerda, this.direita);

  final Widget esquerda;
  final Widget direita;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Expanded(child: esquerda), const SizedBox(width: 20), Expanded(child: direita)],
    );
  }
}
