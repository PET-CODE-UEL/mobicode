import 'package:flutter/material.dart';

import '../../tema.dart';
import '../../widgets/componentes.dart';

// O protótipo não tem tela para "Perguntas frequentes" nem para "Relatar um problema".
// Estes textos são provisórios, para a navegação não terminar em nada.

const _perguntas = [
  (
    'Como recarrego meu cartão?',
    'Na aba Cartão, toque em "Recarga de créditos", escolha o cartão e a quantidade. O pagamento é feito numa página externa.',
  ),
  (
    'Como uso o celular no ônibus?',
    'Toque no cartão para abrir o cartão virtual e encoste o celular no leitor da catraca. O NFC do aparelho precisa estar ligado.',
  ),
  (
    'Como peço o passe estudantil?',
    'Na aba Cartão, toque em "Solicitar/renovar passe estudantil" e siga as etapas. O app gera o formulário para a instituição assinar.',
  ),
  (
    'Posso usar o app sem conta?',
    'Sim. Sem login dá para consultar linhas, pontos e rotas. Cartão, recarga e itens salvos precisam de conta.',
  ),
];

void mostrarPerguntasFrequentes(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Cores.superficie,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .8),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(8, 20, 8, 20),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Perguntas frequentes', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
            ),
            for (final (pergunta, resposta) in _perguntas)
              ExpansionTile(
                title: Text(pergunta, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                iconColor: Cores.teal,
                shape: const Border(),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                children: [
                  Text(resposta, style: TextStyle(fontSize: 15, color: Cores.textoSecundario)),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}

Future<void> relatarProblema(BuildContext context) async {
  final texto = TextEditingController();
  final enviar = await showDialog<bool>(
    context: context,
    builder: (contexto) => AlertDialog(
      backgroundColor: Cores.fundo,
      title: const Text('Relatar um problema'),
      content: TextField(
        controller: texto,
        autofocus: true,
        maxLines: 5,
        decoration: InputDecoration(
          hintText: 'Conte o que aconteceu',
          border: OutlineInputBorder(),
          enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Cores.borda)),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(contexto).pop(false), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () => Navigator.of(contexto).pop(true),
          style: FilledButton.styleFrom(backgroundColor: Cores.laranja),
          child: const Text('Enviar'),
        ),
      ],
    ),
  );
  final vazio = texto.text.trim().isEmpty;
  texto.dispose();
  if (enviar == true && context.mounted) {
    avisar(context, vazio ? 'Escreva o problema antes de enviar' : 'Obrigado! Seu relato foi enviado');
  }
}
