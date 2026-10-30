import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../tema.dart';

/// Campo com rótulo em cima e linha embaixo, como no protótipo.
class Campo extends StatelessWidget {
  const Campo({
    super.key,
    required this.rotulo,
    this.chaveCampo,
    this.rotuloExtra,
    this.dica,
    this.ajuda,
    this.controller,
    this.validator,
    this.teclado,
    this.formatadores,
    this.acao,
    this.aoEnviar,
    this.autofill,
    this.obscuro = false,
    this.somenteLeitura = false,
    this.aoTocar,
    this.sufixo,
  });

  final String rotulo;

  /// Para validar só este campo, ex.: depois de preencher pelo seletor de data.
  final GlobalKey<FormFieldState<String>>? chaveCampo;

  /// Complemento em fonte mais leve, ex.: "(Rua, nº, bairro, complementos)".
  final String? rotuloExtra;
  final String? dica;
  final String? ajuda;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? teclado;
  final List<TextInputFormatter>? formatadores;
  final TextInputAction? acao;
  final ValueChanged<String>? aoEnviar;
  final Iterable<String>? autofill;
  final bool obscuro;
  final bool somenteLeitura;
  final VoidCallback? aoTocar;
  final Widget? sufixo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: rotulo,
            children: [
              if (rotuloExtra != null)
                TextSpan(text: ' $rotuloExtra', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w300)),
            ],
          ),
          style: TextStyle(fontSize: 14, color: Cores.textoSecundario),
        ),
        TextFormField(
          key: chaveCampo,
          controller: controller,
          validator: validator,
          keyboardType: teclado,
          inputFormatters: formatadores,
          textInputAction: acao,
          onFieldSubmitted: aoEnviar,
          autofillHints: autofill,
          obscureText: obscuro,
          readOnly: somenteLeitura,
          onTap: aoTocar,
          style: TextStyle(fontSize: 16, color: Cores.texto),
          decoration: InputDecoration(hintText: dica, helperText: ajuda, suffixIcon: sufixo),
        ),
      ],
    );
  }
}

/// [Campo] de senha com o olho para mostrar e esconder.
class CampoSenha extends StatefulWidget {
  const CampoSenha({
    super.key,
    required this.rotulo,
    this.dica = 'Digite sua senha',
    this.ajuda,
    this.controller,
    this.validator,
    this.acao,
    this.aoEnviar,
    this.autofill,
  });

  final String rotulo;
  final String dica;
  final String? ajuda;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputAction? acao;
  final ValueChanged<String>? aoEnviar;
  final Iterable<String>? autofill;

  @override
  State<CampoSenha> createState() => _CampoSenhaState();
}

class _CampoSenhaState extends State<CampoSenha> {
  var _visivel = false;

  @override
  Widget build(BuildContext context) {
    return Campo(
      rotulo: widget.rotulo,
      dica: widget.dica,
      ajuda: widget.ajuda,
      controller: widget.controller,
      validator: widget.validator,
      acao: widget.acao,
      aoEnviar: widget.aoEnviar,
      autofill: widget.autofill,
      obscuro: !_visivel,
      teclado: TextInputType.visiblePassword,
      sufixo: IconButton(
        tooltip: _visivel ? 'Esconder senha' : 'Mostrar senha',
        icon: Icon(_visivel ? Symbols.visibility_off_rounded : Symbols.visibility_rounded),
        onPressed: () => setState(() => _visivel = !_visivel),
      ),
    );
  }
}

/// Mensagem de erro vinda do servidor, entre os campos e o botão.
class MensagemErro extends StatelessWidget {
  const MensagemErro(this.mensagem, {super.key});

  final String mensagem;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Symbols.error_rounded, color: Cores.erro, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(mensagem, style: TextStyle(color: Cores.erro, fontSize: 14))),
      ],
    );
  }
}

/// [Campo] de data que abre o calendário, em "dia/mês/ano".
class CampoData extends StatefulWidget {
  const CampoData({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.aoMudar,
    this.mensagemVazio = 'Informe a data de nascimento',
  });

  final String rotulo;
  final DateTime? valor;
  final ValueChanged<DateTime> aoMudar;

  /// null deixa o campo opcional.
  final String? mensagemVazio;

  @override
  State<CampoData> createState() => _CampoDataState();
}

class _CampoDataState extends State<CampoData> {
  final _chave = GlobalKey<FormFieldState<String>>();
  late final _texto = TextEditingController(text: _formatar(widget.valor));

  static String _formatar(DateTime? d) =>
      d == null ? '' : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  void didUpdateWidget(CampoData antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.valor != widget.valor) _texto.text = _formatar(widget.valor);
  }

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _escolher() async {
    final hoje = DateTime.now();
    final escolhida = await showDatePicker(
      context: context,
      initialDate: widget.valor ?? DateTime(hoje.year - 18, hoje.month, hoje.day),
      firstDate: DateTime(1900),
      lastDate: hoje,
      helpText: widget.rotulo,
    );
    if (escolhida == null) return;
    widget.aoMudar(escolhida);
    _texto.text = _formatar(escolhida);
    // Campo somente leitura: a mudança não conta como interação para o autovalidate
    if (_chave.currentState?.hasError ?? false) _chave.currentState!.validate();
  }

  @override
  Widget build(BuildContext context) {
    return Campo(
      rotulo: widget.rotulo,
      chaveCampo: _chave,
      dica: 'dia/mês/ano',
      controller: _texto,
      somenteLeitura: true,
      aoTocar: _escolher,
      sufixo: const Icon(Symbols.calendar_today_rounded, fill: 1),
      validator: (_) => widget.mensagemVazio != null && widget.valor == null ? widget.mensagemVazio : null,
    );
  }
}
