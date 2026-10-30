import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../dados/conta.dart';
import '../../dados/modelos.dart';
import '../../navegacao.dart';
import '../../tema.dart';
import '../../widgets/componentes.dart';
import 'passe_formulario_tela.dart';

/// Com cartão de estudante, pergunta se é renovação ou pedido novo.
Future<void> abrirPasse(BuildContext context) async {
  final estudante = conta.cartoes.value.where((c) => c.tipo == TipoCartao.estudante).firstOrNull;
  var renovacao = false;
  if (estudante != null) {
    final escolha = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Cores.superficie,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (contexto) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Passe estudantil', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Botao(
                'Renovar passe (cartão ${estudante.numero})',
                cor: Cores.teal,
                icone: Symbols.autorenew_rounded,
                tamanhoFonte: 16,
                aoTocar: () => Navigator.of(contexto).pop(true),
              ),
              const SizedBox(height: 10),
              BotaoContorno(
                'Solicitar um passe novo',
                icone: Symbols.add_rounded,
                tamanhoFonte: 16,
                aoTocar: () => Navigator.of(contexto).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
    if (escolha == null) return;
    renovacao = escolha;
  }
  if (context.mounted) await abrirTelaCheia(context, PasseInicioTela(renovacao: renovacao));
}

/// Como funciona e documentos necessários (solicitar-passe 01, renovar-passe 02).
class PasseInicioTela extends StatelessWidget {
  const PasseInicioTela({super.key, required this.renovacao});

  final bool renovacao;

  @override
  Widget build(BuildContext context) {
    const negrito = TextStyle(fontWeight: FontWeight.w700);
    return Scaffold(
      appBar: Cabecalho(tituloPasse(renovacao)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
        children: [
          const _Cartao(
            titulo: 'Como funciona?',
            itens: [
              TextSpan(text: 'Preencha seus dados no formulário dentro do aplicativo'),
              TextSpan(text: 'Imprima o formulário e os outros documentos que precisam ser assinados'),
              TextSpan(text: 'Leve esses documentos na sua instituição de ensino para assinatura'),
              TextSpan(text: 'Escaneie os documentos assinados e mande pela aba "Solicitar passe estudantil"'),
            ],
          ),
          const SizedBox(height: 20),
          const _Cartao(
            titulo: 'Documentos necessários',
            itens: [
              TextSpan(
                text: 'Cópia da Carteira de Identidade Nacional (CIN), Registro Geral (RG) OU Certidão de Nascimento',
                children: [
                  TextSpan(
                    text: '\n    a. MENORES DE IDADE: Cópia da Carteira de Identidade Nacional (CIN), Registro Geral (RG) ',
                  ),
                  TextSpan(text: 'OU', style: negrito),
                  TextSpan(text: ' Certidão de Nascimento '),
                  TextSpan(text: 'do Responsável', style: negrito),
                ],
              ),
              TextSpan(text: 'Comprovante de Residência'),
              TextSpan(text: 'Formulário de Solicitação de Créditos Escolares (preenchido no aplicativo)*'),
              TextSpan(text: 'Grade curricular atualizada*'),
              TextSpan(text: 'Comprovante de matrícula*'),
            ],
          ),
          const SizedBox(height: 24),
          Botao(
            'PREENCHER FORMULÁRIO',
            iconeFinal: Symbols.chevron_right_rounded,
            aoTocar: () => abrir(context, PasseFormularioTela(renovacao: renovacao)),
          ),
          const SizedBox(height: 20),
          Text(
            'Já tem algum documento?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Cores.tealEscuro),
          ),
          Center(
            child: TextButton(
              onPressed: () => abrir(context, DocumentosPasseTela(renovacao: renovacao)),
              style: TextButton.styleFrom(foregroundColor: Cores.tealEscuro),
              child: Text(
                'Toque aqui para enviar',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                  decorationColor: Cores.tealEscuro,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String tituloPasse(bool renovacao) => renovacao ? 'Renovar passe estudantil' : 'Solicitar passe estudantil';

class _Cartao extends StatelessWidget {
  const _Cartao({required this.titulo, required this.itens});

  final String titulo;
  final List<TextSpan> itens;

  @override
  Widget build(BuildContext context) {
    return Caixa(
      divisorias: false,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      children: [
        Text(titulo, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (var i = 0; i < itens.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 24, child: Text('${i + 1}.', style: const TextStyle(fontSize: 16))),
                Expanded(child: Text.rich(itens[i], style: const TextStyle(fontSize: 16, height: 1.3))),
              ],
            ),
          ),
      ],
    );
  }
}

/// Envio dos documentos escaneados (solicitar-passe 04, renovar-passe 01). O envio é simulado:
/// marca o documento como enviado, sem arquivo de verdade.
class DocumentosPasseTela extends StatelessWidget {
  const DocumentosPasseTela({super.key, required this.renovacao});

  final bool renovacao;

  static const _obrigatorios = {
    'FORMULARIO',
    'ID_ALUNO',
    'COMPROVANTE_ENDERECO',
    'DECLARACAO_MATRICULA',
    'GRADE_CURRICULAR',
  };

  Future<void> _enviar(BuildContext context, String tipo) async {
    final enviados = conta.documentosEnviados.value;
    if (enviados.contains(tipo)) {
      final remover = await mostrarPopup(
        context,
        titulo: 'Remover documento?',
        texto: 'O arquivo enviado sai da solicitação e você pode mandar outro.',
        acao: 'Remover',
        voltar: 'Manter',
      );
      if (remover) conta.documentosEnviados.value = {...enviados}..remove(tipo);
      return;
    }
    final origem = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Cores.superficie,
      builder: (contexto) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (icone, texto) in const [
              (Symbols.photo_camera_rounded, 'Tirar foto'),
              (Symbols.image_rounded, 'Escolher da galeria'),
              (Symbols.picture_as_pdf_rounded, 'Escolher PDF'),
            ])
              ListTile(
                leading: Icon(icone, color: Cores.teal),
                title: Text(texto),
                onTap: () => Navigator.of(contexto).pop(texto),
              ),
          ],
        ),
      ),
    );
    if (origem == null) return;
    conta.documentosEnviados.value = {...conta.documentosEnviados.value, tipo};
    if (context.mounted) avisar(context, 'Documento anexado');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Cabecalho(tituloPasse(renovacao)),
      body: SignalBuilder(
        builder: (context) {
          final enviados = conta.documentosEnviados.value;
          final completo = enviados.containsAll(_obrigatorios);
          Widget botao(String tipo, String rotulo, {IconData icone = Symbols.add_rounded}) => _BotaoDocumento(
                rotulo: rotulo,
                icone: icone,
                enviado: enviados.contains(tipo),
                aoTocar: () => _enviar(context, tipo),
              );

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            children: [
              const Text('Enviar documentos', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              Caixa(
                children: [
                  _Secao(
                    titulo: 'Formulário de Solicitação de Créditos Escolares',
                    botoes: [
                      _BotaoDocumento(
                        rotulo: 'Preencher',
                        icone: Symbols.edit_rounded,
                        aoTocar: () => abrir(context, PasseFormularioTela(renovacao: renovacao)),
                      ),
                      _BotaoDocumento(
                        rotulo: 'Baixar',
                        icone: Symbols.download_rounded,
                        aoTocar: () => avisar(
                          context,
                          conta.ultimaSolicitacao.value == null
                              ? 'Preencha o formulário antes de baixar'
                              : 'Formulário salvo em Downloads',
                        ),
                      ),
                      botao('FORMULARIO', 'Enviar'),
                    ],
                  ),
                  _Secao(
                    titulo: 'Documentos de Identificação (Aluno)',
                    botoes: [botao('ID_ALUNO', 'CNI, RG ou Cert. de Nascimento'), botao('CPF_ALUNO', 'CPF')],
                  ),
                  _Secao(
                    titulo: 'Documentos de Identificação (Responsável)',
                    botoes: [
                      botao('ID_RESPONSAVEL', 'CNI, RG ou Cert. de Nascimento'),
                      botao('CPF_RESPONSAVEL', 'CPF'),
                    ],
                  ),
                  _Secao(
                    titulo: 'Comprovante de endereço',
                    detalhe: '(conta de energia elétrica, água, telefone fixo, gás, internet fixa ou TV por assinatura)',
                    botoes: [botao('COMPROVANTE_ENDERECO', 'Enviar')],
                  ),
                  _Secao(
                    titulo: 'Declaração de Matrícula',
                    detalhe: '(assinada pela instituição de ensino)',
                    botoes: [botao('DECLARACAO_MATRICULA', 'Enviar')],
                  ),
                  _Secao(
                    titulo: 'Grade Curricular do curso',
                    detalhe: '(assinada pela instituição de ensino)',
                    botoes: [botao('GRADE_CURRICULAR', 'Enviar')],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Botao(
                'Enviar solicitação',
                cor: Cores.laranja,
                iconeFinal: Symbols.send_rounded,
                aoTocar: completo
                    ? () async {
                        await mostrarPopup(
                          context,
                          titulo: 'Solicitação enviada!',
                          texto: 'Seus documentos foram enviados para análise. Acompanhe pela aba Cartão.',
                          acao: 'Voltar para o cartão',
                          fecharTocandoFora: false,
                        );
                        if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
                      }
                    : null,
              ),
              if (!completo)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Faltam ${_obrigatorios.difference(enviados).length} documentos obrigatórios',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Cores.textoSecundario),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Secao extends StatelessWidget {
  const _Secao({required this.titulo, required this.botoes, this.detalhe});

  final String titulo;
  final String? detalhe;
  final List<Widget> botoes;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: const TextStyle(fontSize: 16)),
          if (detalhe != null) Text(detalhe!, style: TextStyle(fontSize: 13, color: Cores.textoSecundario)),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 10, children: botoes),
        ],
      ),
    );
  }
}

class _BotaoDocumento extends StatelessWidget {
  const _BotaoDocumento({required this.rotulo, required this.icone, required this.aoTocar, this.enviado = false});

  final String rotulo;
  final IconData icone;
  final VoidCallback aoTocar;
  final bool enviado;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enviado ? Cores.verdeFundo : Cores.fundo,
      elevation: 1.5,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(enviado ? Symbols.check_rounded : icone, size: 18, color: enviado ? Cores.verde : Cores.escuro),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  enviado ? '$rotulo (enviado)' : rotulo,
                  style: TextStyle(fontSize: 14, color: enviado ? Cores.verde : Cores.escuro),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
