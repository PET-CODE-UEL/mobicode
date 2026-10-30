import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../dados/formatos.dart';
import '../../tema.dart';
import '../../widgets/componentes.dart';

enum _Canal { email, celular }

enum _Estado { vazio, erro, certo }

/// Escolha entre email e celular e o código de seis números (fazer-cadastro 1 a 3 e 6 a 8,
/// confirmar-codigo, codigo-cel-erro, codigo-cel-certio). O envio do código é simulado: ele
/// aparece na própria tela. Devolve true quando o código confere.
class VerificacaoTela extends StatefulWidget {
  const VerificacaoTela({super.key, required this.email, required this.celular});

  final String email;
  final String celular;

  @override
  State<VerificacaoTela> createState() => _VerificacaoTelaState();
}

class _VerificacaoTelaState extends State<VerificacaoTela> {
  late final _email = TextEditingController(text: widget.email);
  late final _celular = TextEditingController(text: widget.celular);
  final _codigo = TextEditingController();
  final _foco = FocusNode();
  final _sorteio = Random();

  _Canal? _canal;
  var _esperado = '';
  var _estado = _Estado.vazio;
  var _ajudaAberta = false;

  @override
  void dispose() {
    _email.dispose();
    _celular.dispose();
    _codigo.dispose();
    _foco.dispose();
    super.dispose();
  }

  void _enviar(_Canal canal) {
    setState(() {
      _canal = canal;
      _esperado = '${100000 + _sorteio.nextInt(900000)}';
      _codigo.clear();
      _estado = _Estado.vazio;
      _ajudaAberta = false;
    });
    _foco.requestFocus();
  }

  void _digitou(String texto) {
    setState(() {
      _estado = texto.length < 6
          ? _Estado.vazio
          : texto == _esperado
              ? _Estado.certo
              : _Estado.erro;
    });
    if (texto.length == 6) _foco.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _canal == null,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) setState(() => _canal = null);
      },
      child: Scaffold(
        appBar: Cabecalho(
          'Fazer Cadastro',
          voltar: true,
          aoVoltar: () => _canal == null ? Navigator.of(context).pop() : setState(() => _canal = null),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          children: _canal == null ? _escolha() : _confirmacao(_canal!),
        ),
      ),
    );
  }

  List<Widget> _escolha() {
    Widget opcao(String titulo, String dica, TextEditingController controller, String botao, _Canal canal, TextInputType teclado) {
      return Caixa(
        divisorias: false,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        children: [
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Cores.laranja),
          ),
          TextField(
            controller: controller,
            keyboardType: teclado,
            textAlign: TextAlign.center,
            decoration: InputDecoration(hintText: dica),
          ),
          const SizedBox(height: 14),
          Botao(botao, iconeFinal: Symbols.chevron_right_rounded, altura: 44, tamanhoFonte: 17, aoTocar: () => _enviar(canal)),
        ],
      );
    }

    return [
      Text(
        'Escolha uma forma de confirmar',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Cores.textoSecundario),
      ),
      const SizedBox(height: 16),
      opcao('E-mail', 'Digite seu email', _email, 'Confirmar email', _Canal.email, TextInputType.emailAddress),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Text('OU', textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
      ),
      opcao('Celular', 'Digite seu número', _celular, 'Confirmar celular', _Canal.celular, TextInputType.phone),
    ];
  }

  List<Widget> _confirmacao(_Canal canal) {
    final destino = canal == _Canal.email ? _email.text.trim() : celular(_celular.text.trim());
    final (fundo, borda, texto) = switch (_estado) {
      _Estado.vazio => (Cores.fundo, Cores.borda, Cores.escuro),
      _Estado.erro => (Cores.erroFundo, Cores.erro, Cores.erro),
      _Estado.certo => (Cores.verdeFundo, Cores.verde, Cores.verde),
    };
    return [
      Caixa(
        divisorias: false,
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
        children: [
          Text(
            canal == _Canal.email ? 'Vamos confirmar seu email' : 'Vamos confirmar seu celular',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Cores.textoSecundario),
          ),
          const SizedBox(height: 10),
          Text(
            'Digite abaixo o código de seis números enviado para',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Cores.textoSecundario),
          ),
          Text(
            destino,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Cores.laranja),
          ),
          const SizedBox(height: 20),
          Text(
            'CÓDIGO',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Cores.textoSecundario),
          ),
          const SizedBox(height: 12),
          // As caixas só desenham; um campo transparente por cima recebe o toque e os números
          Stack(
            children: [
              Row(
                children: [
                  for (var i = 0; i < 6; i++)
                    Expanded(
                      child: Container(
                        height: 62,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: fundo,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: borda, width: _estado == _Estado.vazio ? 1 : 1.5),
                        ),
                        child: i < _codigo.text.length
                            ? Text(_codigo.text[i], style: TextStyle(fontSize: 24, color: texto))
                            // Caixa vazia: um tracinho, como no protótipo
                            : Container(width: 14, height: 3, color: Cores.textoSecundario),
                      ),
                    ),
                ],
              ),
              Positioned.fill(
                child: TextField(
                  controller: _codigo,
                  focusNode: _foco,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                  onChanged: _digitou,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  expands: true,
                  maxLines: null,
                  showCursor: false,
                  enableInteractiveSelection: false,
                  style: const TextStyle(color: Colors.transparent),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    counterText: '',
                  ),
                ),
              ),
            ],
          ),
          if (_estado == _Estado.erro) ...[
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Código errado ou inválido.', style: TextStyle(color: Cores.erro)),
                  const TextSpan(text: ' Verifique se digitou corretamente ou '),
                  WidgetSpan(
                    child: GestureDetector(
                      onTap: () => _enviar(canal),
                      child: Text(
                        'receba de novo.',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Cores.tealEscuro,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              style: const TextStyle(fontSize: 13),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Cores.tealFundo, borderRadius: BorderRadius.circular(8)),
            child: Text(
              'Ambiente de teste: nenhuma mensagem é enviada. Use o código $_esperado.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Cores.tealEscuro),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _ajudaAberta = !_ajudaAberta),
              icon: Icon(_ajudaAberta ? Symbols.expand_less_rounded : Symbols.expand_more_rounded, size: 18),
              iconAlignment: IconAlignment.end,
              label: const Text('Não achou o código?'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Cores.tealEscuro,
                backgroundColor: Cores.tealFundo,
                side: BorderSide(color: Cores.teal),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          if (_ajudaAberta) ...[
            TextButton(onPressed: () => _enviar(canal), child: const Text('Reenviar o código')),
            TextButton(
              onPressed: () => setState(() => _canal = null),
              child: Text(canal == _Canal.email ? 'Confirmar pelo celular' : 'Confirmar pelo email'),
            ),
          ],
        ],
      ),
      const SizedBox(height: 18),
      Botao(
        'CONTINUAR',
        iconeFinal: Symbols.chevron_right_rounded,
        aoTocar: _estado == _Estado.certo ? () => Navigator.of(context).pop(true) : null,
      ),
    ];
  }
}
