import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../dados/conta.dart';
import '../../dados/formatos.dart';
import '../../dados/modelos.dart';
import '../../navegacao.dart';
import '../../tema.dart';
import '../../widgets/campo.dart';
import '../../widgets/componentes.dart';
import '../perfil/editar_informacoes_tela.dart';
import 'passe_inicio_tela.dart';

/// As quatro etapas do formulário do passe: dados pessoais, instituição, revisão e formulário
/// gerado (solicitar-passe 02, 03, 05 e 06; renovar-passe 03 a 06). Na renovação os dados do
/// aluno mostram também o cartão de estudante e a isenção atual.
class PasseFormularioTela extends StatefulWidget {
  const PasseFormularioTela({super.key, required this.renovacao});

  final bool renovacao;

  @override
  State<PasseFormularioTela> createState() => _PasseFormularioTelaState();
}

class _PasseFormularioTelaState extends State<PasseFormularioTela> {
  final _form = GlobalKey<FormState>();
  late final _instituicao = TextEditingController(text: conta.ultimaSolicitacao.value?.instituicao);
  late final _linhas = TextEditingController(text: conta.ultimaSolicitacao.value?.linhas.join(', '));
  late Isencao? _isencao = conta.ultimaSolicitacao.value?.isencao;
  var _etapa = 0;
  var _gerando = false;

  @override
  void dispose() {
    _instituicao.dispose();
    _linhas.dispose();
    super.dispose();
  }

  List<String> get _codigos => [
        for (final c in _linhas.text.split(RegExp(r'[,;\s]+'))) if (c.isNotEmpty) c,
      ];

  void _voltar() {
    if (_etapa > 0 && _etapa < 3) {
      setState(() => _etapa--);
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _gerar() async {
    setState(() => _gerando = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    conta.ultimaSolicitacao.value = SolicitacaoPasse(
      renovacao: widget.renovacao,
      instituicao: _instituicao.text.trim(),
      isencao: _isencao!,
      linhas: _codigos,
    );
    if (mounted) {
      setState(() {
        _gerando = false;
        _etapa = 3;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _etapa == 0 || _etapa == 3,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _voltar();
      },
      child: Scaffold(
        appBar: Cabecalho(tituloPasse(widget.renovacao), voltar: true, aoVoltar: _voltar),
        body: SignalBuilder(
          builder: (context) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
            children: [
              _Progresso(_etapa),
              const SizedBox(height: 20),
              ...switch (_etapa) {
                0 => _dadosPessoais(),
                1 => _dadosInstituicao(),
                2 => _revisao(),
                _ => _gerado(),
              },
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _dadosPessoais() {
    final perfil = conta.perfil.value!;
    final resp = conta.responsavel.value;
    final incompleto = perfil.cpf.isEmpty || perfil.nascimento == null || perfil.endereco.isEmpty;
    final semResponsavel = perfil.menorDeIdade && resp == null;
    return [
      _DadosAluno(perfil, renovacao: widget.renovacao),
      if (resp != null) ...[const SizedBox(height: 16), _DadosResponsavel(resp)],
      if (incompleto || semResponsavel) ...[
        const SizedBox(height: 16),
        MensagemErro(
          semResponsavel
              ? 'Menores de 18 anos precisam dos dados do responsável'
              : 'Complete CPF, data de nascimento e endereço antes de continuar',
        ),
        const SizedBox(height: 10),
        BotaoContorno(
          'Completar meus dados',
          icone: Symbols.edit_rounded,
          aoTocar: () => abrir(context, const EditarInformacoesTela()),
        ),
      ],
      const SizedBox(height: 20),
      Botao(
        'PREENCHER DADOS DA\nINSTITUIÇÃO DE ENSINO',
        iconeFinal: Symbols.chevron_right_rounded,
        altura: 60,
        tamanhoFonte: 16,
        aoTocar: incompleto || semResponsavel ? null : () => setState(() => _etapa = 1),
      ),
    ];
  }

  List<Widget> _dadosInstituicao() => [
        Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: Caixa(
            divisorias: false,
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
            children: [
              Campo(
                rotulo: 'Nome da Instituição',
                dica: 'Ex.: Colégio Estadual Vicente Rijo',
                controller: _instituicao,
                validator: (v) => (v ?? '').trim().isEmpty ? 'Informe a instituição de ensino' : null,
              ),
              const SizedBox(height: 22),
              Text('Tipo de Isenção', style: TextStyle(fontSize: 14, color: Cores.textoSecundario)),
              FormField<Isencao>(
                initialValue: _isencao,
                validator: (_) => _isencao == null ? 'Escolha o tipo de isenção' : null,
                builder: (campo) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RadioGroup<Isencao>(
                      groupValue: _isencao,
                      onChanged: (v) {
                        setState(() => _isencao = v);
                        campo.didChange(v);
                      },
                      child: Wrap(
                        children: [
                          for (final i in Isencao.values)
                            InkWell(
                              onTap: () {
                                setState(() => _isencao = i);
                                campo.didChange(i);
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Radio<Isencao>(value: i, activeColor: Cores.teal),
                                  Text(i.rotulo, style: const TextStyle(fontSize: 16)),
                                  const SizedBox(width: 12),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (campo.hasError)
                      Text(campo.errorText!, style: TextStyle(color: Cores.erro, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Campo(
                rotulo: 'Linhas de ônibus necessárias (digite até 4)',
                dica: 'Ex.: 803, 804, 550, 213',
                controller: _linhas,
                teclado: TextInputType.number,
                sufixo: const Icon(Symbols.directions_bus_rounded),
                validator: (_) {
                  final codigos = _codigos;
                  if (codigos.isEmpty) return 'Informe pelo menos uma linha';
                  if (codigos.length > 4) return 'No máximo 4 linhas';
                  if (codigos.any((c) => !RegExp(r'^\d{2,4}$').hasMatch(c))) return 'Use só os números das linhas';
                  return null;
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Botao(
          'REVISAR INFORMAÇÕES',
          iconeFinal: Symbols.chevron_right_rounded,
          aoTocar: () {
            if (_form.currentState!.validate()) setState(() => _etapa = 2);
          },
        ),
      ];

  List<Widget> _revisao() {
    final resp = conta.responsavel.value;
    return [
      _DadosAluno(conta.perfil.value!, renovacao: widget.renovacao),
      if (resp != null) ...[const SizedBox(height: 16), _DadosResponsavel(resp)],
      const SizedBox(height: 16),
      _CaixaDados(
        titulo: 'DADOS DA INSTITUIÇÃO',
        rodape: GestureDetector(
          onTap: () => setState(() => _etapa = 1),
          child: Text.rich(
            TextSpan(
              text: 'Algo errado? ',
              children: [
                TextSpan(text: 'Toque aqui para corrigir informações', style: TextStyle(decoration: TextDecoration.underline)),
              ],
            ),
            style: TextStyle(fontSize: 13, color: Cores.tealEscuro),
          ),
        ),
        dados: [
          [('Nome da Instituição de Ensino', _instituicao.text.trim())],
          [('Tipo de isenção', _isencao!.rotulo)],
          [('Linhas necessárias', _codigos.join(', '))],
        ],
      ),
      const SizedBox(height: 20),
      Botao(
        'GERAR FORMULÁRIO',
        cor: Cores.laranja,
        iconeFinal: Symbols.chevron_right_rounded,
        carregando: _gerando,
        aoTocar: _gerar,
      ),
    ];
  }

  List<Widget> _gerado() {
    const negrito = TextStyle(fontWeight: FontWeight.w700);
    return [
      const SizedBox(height: 16),
      Text(
        'FORMULÁRIO GERADO COM SUCESSO!',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Cores.tealEscuro),
      ),
      const SizedBox(height: 16),
      const Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'Imprima', style: negrito),
            TextSpan(text: ' o arquivo, '),
            TextSpan(text: 'termine de preencher', style: negrito),
            TextSpan(text: ' sua parte e '),
            TextSpan(text: 'leve até a instituição de ensino para assinar.', style: negrito),
            TextSpan(text: '\n\nÉ recomendável levar também a '),
            TextSpan(text: 'Grade Curricular', style: negrito),
            TextSpan(text: ' e o '),
            TextSpan(text: 'Comprovante de Matrícula', style: negrito),
          ],
        ),
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 16, height: 1.3),
      ),
      const SizedBox(height: 22),
      Row(
        children: [
          Expanded(
            flex: 3,
            child: Botao(
              'Baixar formulário',
              icone: Symbols.download_rounded,
              tamanhoFonte: 15,
              altura: 44,
              aoTocar: () => avisar(context, 'Formulário salvo em Downloads'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: BotaoContorno(
              'Ver prévia',
              icone: Symbols.picture_as_pdf_rounded,
              tamanhoFonte: 15,
              altura: 44,
              aoTocar: () => _previa(context),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Botao(
        'Voltar para o início',
        cor: Cores.laranja,
        icone: Symbols.chevron_left_rounded,
        aoTocar: () {
          Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
          irParaAba(Aba.inicio);
        },
      ),
    ];
  }

  /// Prévia simplificada do PDF que a instituição vai assinar.
  void _previa(BuildContext context) {
    final perfil = conta.perfil.value!;
    final s = conta.ultimaSolicitacao.value!;
    showDialog<void>(
      context: context,
      builder: (contexto) => Dialog(
        backgroundColor: Cores.superficie,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'FORMULÁRIO DE SOLICITAÇÃO DE CRÉDITOS ESCOLARES',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const Divider(height: 24),
              for (final (rotulo, valor) in [
                ('Tipo', s.renovacao ? 'Renovação' : 'Solicitação'),
                ('Aluno', perfil.nomeCompleto),
                ('CPF', cpf(perfil.cpf)),
                ('Nascimento', perfil.nascimento == null ? '' : data(perfil.nascimento!)),
                ('Instituição', s.instituicao),
                ('Isenção', s.isencao.rotulo),
                ('Linhas', s.linhas.join(', ')),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text.rich(
                    TextSpan(
                      text: '$rotulo: ',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      children: [TextSpan(text: valor, style: const TextStyle(fontWeight: FontWeight.w400))],
                    ),
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              const SizedBox(height: 24),
              const Text('______________________________\nAssinatura e carimbo da instituição', style: TextStyle(fontSize: 12)),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: () => Navigator.of(contexto).pop(), child: const Text('Fechar')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quatro traços que ficam laranja conforme avança, com o check no fim.
class _Progresso extends StatelessWidget {
  const _Progresso(this.etapa);

  final int etapa;

  @override
  Widget build(BuildContext context) {
    final concluido = etapa >= 3;
    return Row(
      children: [
        for (var i = 0; i < 4; i++) ...[
          Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: i <= etapa ? Cores.laranja : Cores.borda,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
        Container(
          width: concluido ? 26 : 18,
          height: concluido ? 26 : 18,
          decoration: BoxDecoration(color: concluido ? Cores.laranja : Cores.borda, shape: BoxShape.circle),
          child: Icon(Symbols.check_rounded, color: Colors.white, size: concluido ? 20 : 14),
        ),
      ],
    );
  }
}

class _DadosAluno extends StatelessWidget {
  const _DadosAluno(this.perfil, {required this.renovacao});

  final Perfil perfil;
  final bool renovacao;

  @override
  Widget build(BuildContext context) {
    final estudante = conta.cartoes.value.where((c) => c.tipo == TipoCartao.estudante).firstOrNull;
    return _CaixaDados(
      titulo: 'DADOS DO ALUNO',
      dados: [
        [('Nome Completo', perfil.nomeCompleto)],
        [('CPF', perfil.cpf.isEmpty ? '' : cpf(perfil.cpf)), ('RG', perfil.rg)],
        [('Data de nascimento', perfil.nascimento == null ? '' : data(perfil.nascimento!))],
        [('Telefone', celular(perfil.celular))],
        [('Endereço', [perfil.endereco, if (perfil.cep.length == 8) '${perfil.cep.substring(0, 5)}-${perfil.cep.substring(5)}'].join('\n'))],
        if (renovacao && estudante != null)
          [
            ('Nº do Cartão Transporte', estudante.numero),
            ('Isenção', estudante.isencao == 'INTEGRAL' ? Isencao.integral.rotulo : Isencao.parcial.rotulo),
          ],
      ],
    );
  }
}

class _DadosResponsavel extends StatelessWidget {
  const _DadosResponsavel(this.resp);

  final Responsavel resp;

  @override
  Widget build(BuildContext context) {
    return _CaixaDados(
      titulo: 'DADOS DO RESPONSÁVEL',
      dados: [
        [('Nome Completo', resp.nomeCompleto)],
        [('CPF', cpf(resp.cpf)), ('RG', resp.rg)],
        [('Data de nascimento', data(resp.nascimento))],
        [('Telefone', celular(resp.telefone))],
      ],
    );
  }
}

/// Caixa só de leitura com pares rótulo e valor, uma ou duas colunas por linha.
class _CaixaDados extends StatelessWidget {
  const _CaixaDados({required this.titulo, required this.dados, this.rodape});

  final String titulo;
  final List<List<(String, String)>> dados;
  final Widget? rodape;

  @override
  Widget build(BuildContext context) {
    return CaixaFormulario(
      titulo: titulo,
      children: [
        for (final linha in dados)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (rotulo, valor) in linha)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rotulo, style: TextStyle(fontSize: 14, color: Cores.textoSecundario)),
                        Text(
                          valor.isEmpty ? 'Não informado' : valor,
                          style: TextStyle(fontSize: 17, color: Cores.placeholder),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ?rodape,
      ],
    );
  }
}
