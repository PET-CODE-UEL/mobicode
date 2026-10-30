import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../dados/modelos.dart';
import '../tema.dart';

/// Barra teal do topo. A seta de voltar aparece sozinha quando há tela para voltar.
class Cabecalho extends StatelessWidget implements PreferredSizeWidget {
  const Cabecalho(this.titulo, {super.key, this.voltar, this.aoVoltar});

  final String titulo;

  /// null decide pelo Navigator.
  final bool? voltar;
  final VoidCallback? aoVoltar;

  @override
  Size get preferredSize => const Size.fromHeight(80);

  @override
  Widget build(BuildContext context) {
    final podeVoltar = voltar ?? Navigator.of(context).canPop();
    return AppBar(
      backgroundColor: Cores.teal,
      foregroundColor: Cores.escuro,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 80,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leadingWidth: 64,
      leading: podeVoltar
          ? IconButton(
              tooltip: 'Voltar',
              icon: const Icon(Symbols.arrow_circle_left_rounded, size: 32, weight: 300),
              onPressed: aoVoltar ?? () => Navigator.of(context).maybePop(),
            )
          : null,
      // Títulos longos encolhem em vez de cortar
      title: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          titulo,
          maxLines: 1,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500, color: Cores.escuro),
        ),
      ),
    );
  }
}

class TituloSecao extends StatelessWidget {
  const TituloSecao(this.titulo, {super.key, this.icone, this.padding = const EdgeInsets.fromLTRB(5, 0, 5, 12)});

  final String titulo;
  final IconData? icone;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          if (icone != null) ...[
            Icon(icone, color: Cores.laranja, size: 28),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              titulo,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600, color: Cores.texto),
            ),
          ),
        ],
      ),
    );
  }
}

/// Caixa branca de borda fina com os itens separados por linha.
class Caixa extends StatelessWidget {
  const Caixa({super.key, required this.children, this.padding = EdgeInsets.zero, this.divisorias = true});

  final List<Widget> children;
  final EdgeInsets padding;
  final bool divisorias;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: padding,
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Cores.borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0 && divisorias) Divider(height: 1, thickness: 1, color: Cores.borda),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Item de lista: ícone ou chip à esquerda, título e subtítulo, e um texto com seta à direita.
class ItemLista extends StatelessWidget {
  const ItemLista({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.inicio,
    this.fim,
    this.aoTocar,
    Color? corTitulo,
    this.seta = true,
    this.abaixo,
    this.fundo,
  }) : _corTitulo = corTitulo;

  final String titulo;
  final String? subtitulo;
  final Widget? inicio;
  final String? fim;
  final VoidCallback? aoTocar;
  final Color? _corTitulo;
  Color get corTitulo => _corTitulo ?? Cores.texto;
  final bool seta;

  /// Conteúdo extra sob o título, ex.: os chips das linhas de um ponto.
  final Widget? abaixo;
  final Color? fundo;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: fundo ?? Cores.superficie,
      child: InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Row(
            children: [
              if (inicio != null) ...[inicio!, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: corTitulo),
                    ),
                    if (subtitulo != null)
                      Text(
                        subtitulo!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: Cores.textoSecundario),
                      ),
                    if (abaixo != null) ...[const SizedBox(height: 6), abaixo!],
                  ],
                ),
              ),
              if (fim != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Text(fim!, style: TextStyle(fontSize: 15, color: Cores.textoSecundario)),
                ),
              if (seta) Icon(Symbols.chevron_right_rounded, color: Cores.textoSecundario),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Ver todas", "Ver menos": link sublinhado centralizado no rodapé de uma [Caixa].
class LinkAcao extends StatelessWidget {
  const LinkAcao(this.rotulo, {super.key, required this.aoTocar});

  final String rotulo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Text(
          rotulo,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Cores.tealEscuro,
            decoration: TextDecoration.underline,
            decorationColor: Cores.tealEscuro,
          ),
        ),
      ),
    );
  }
}

/// Número da linha numa caixinha com a faixa de cor embaixo.
class ChipLinha extends StatelessWidget {
  const ChipLinha(this.codigo, {super.key, this.destaque = false, this.pequeno = false, Color? cor}) : _cor = cor;

  final String codigo;

  /// Número em teal, usado para as linhas salvas.
  final bool destaque;
  final bool pequeno;
  final Color? _cor;
  Color get cor => _cor ?? Cores.teal;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: Cores.escuro, width: pequeno ? 1 : 1.3),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: pequeno ? 4 : 5),
            child: Text(
              codigo,
              style: TextStyle(
                fontSize: pequeno ? 12 : 17,
                height: 1.25,
                fontWeight: FontWeight.w500,
                color: destaque ? Cores.teal : Cores.escuro,
              ),
            ),
          ),
          Container(height: pequeno ? 2.5 : 3.5, width: pequeno ? 30 : 44, color: cor),
        ],
      ),
    );
  }
}

class Botao extends StatelessWidget {
  const Botao(
    this.rotulo, {
    super.key,
    required this.aoTocar,
    Color? cor,
    this.icone,
    this.iconeFinal,
    this.carregando = false,
    this.altura = 48,
    this.tamanhoFonte = 18,
  }) : _cor = cor;

  final String rotulo;
  final VoidCallback? aoTocar;
  final Color? _cor;
  Color get cor => _cor ?? Cores.escuro;
  final IconData? icone;
  final IconData? iconeFinal;
  final bool carregando;
  final double altura;
  final double tamanhoFonte;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: carregando ? null : aoTocar,
      style: FilledButton.styleFrom(
        backgroundColor: cor,
        foregroundColor: textoSobre(cor),
        disabledBackgroundColor: carregando ? cor.withValues(alpha: .7) : Cores.borda,
        disabledForegroundColor: Colors.white,
        minimumSize: Size.fromHeight(altura),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 2,
        textStyle: TextStyle(fontFamily: 'Figtree', fontSize: tamanhoFonte, fontWeight: FontWeight.w500),
      ),
      child: carregando
          ? const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icone != null) ...[Icon(icone, size: tamanhoFonte + 6), const SizedBox(width: 8)],
                Flexible(child: Text(rotulo, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis)),
                if (iconeFinal != null) ...[const SizedBox(width: 8), Icon(iconeFinal, size: tamanhoFonte + 6)],
              ],
            ),
    );
  }
}

class BotaoContorno extends StatelessWidget {
  const BotaoContorno(
    this.rotulo, {
    super.key,
    required this.aoTocar,
    this.icone,
    this.iconeFinal,
    this.altura = 48,
    this.tamanhoFonte = 18,
  });

  final String rotulo;
  final VoidCallback? aoTocar;
  final IconData? icone;
  final IconData? iconeFinal;
  final double altura;
  final double tamanhoFonte;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: aoTocar,
      style: OutlinedButton.styleFrom(
        backgroundColor: Cores.superficie,
        foregroundColor: Cores.escuro,
        disabledForegroundColor: Cores.placeholder,
        minimumSize: Size.fromHeight(altura),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        side: BorderSide(color: aoTocar == null ? Cores.borda : Cores.tealClaro, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: TextStyle(fontFamily: 'Figtree', fontSize: tamanhoFonte),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icone != null) ...[Icon(icone, size: tamanhoFonte + 4), const SizedBox(width: 8)],
          Flexible(child: Text(rotulo, overflow: TextOverflow.ellipsis)),
          if (iconeFinal != null) ...[const SizedBox(width: 6), Icon(iconeFinal, size: tamanhoFonte + 4)],
        ],
      ),
    );
  }
}

/// Seção sem conteúdo, com ação opcional.
class Vazio extends StatelessWidget {
  const Vazio(this.texto, {super.key, this.acao});

  final String texto;
  final (String, VoidCallback)? acao;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Cores.borda),
      ),
      child: Column(
        children: [
          Text(
            texto,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Cores.placeholder),
          ),
          if (acao case (final rotulo, final aoTocar)) ...[
            const SizedBox(height: 12),
            FilledButton(
              onPressed: aoTocar,
              style: FilledButton.styleFrom(
                backgroundColor: Cores.teal,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(rotulo),
            ),
          ],
        ],
      ),
    );
  }
}

/// Popup no estilo do protótipo: título, texto, botão laranja e link para voltar.
/// Devolve true se tocou no botão principal.
Future<bool> mostrarPopup(
  BuildContext context, {
  String? titulo,
  required String texto,
  required String acao,
  IconData? iconeAcao,
  Color? corAcao,
  String? voltar,
  bool fecharTocandoFora = true,
}) async {
  final resposta = await showDialog<bool>(
    context: context,
    barrierDismissible: fecharTocandoFora,
    builder: (contexto) => Dialog(
      backgroundColor: Cores.fundo,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (titulo != null) ...[
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Cores.texto),
              ),
              const SizedBox(height: 10),
            ],
            Text(
              texto,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w300, color: Cores.texto),
            ),
            const SizedBox(height: 20),
            Botao(
              acao,
              cor: corAcao ?? Cores.laranja,
              iconeFinal: iconeAcao,
              altura: 44,
              tamanhoFonte: 16,
              aoTocar: () => Navigator.of(contexto).pop(true),
            ),
            if (voltar != null)
              TextButton(
                onPressed: () => Navigator.of(contexto).pop(false),
                style: TextButton.styleFrom(foregroundColor: Cores.tealEscuro),
                child: Text(
                  voltar,
                  textAlign: TextAlign.center,
                  style: TextStyle(decoration: TextDecoration.underline, decorationColor: Cores.tealEscuro),
                ),
              )
            else
              const SizedBox(height: 12),
          ],
        ),
      ),
    ),
  );
  return resposta ?? false;
}

void avisar(BuildContext context, String mensagem) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensagem)));
}

/// Para o que o protótipo mostra mas não tem tela nem backend.
void emBreve(BuildContext context) => avisar(context, 'Disponível em breve');

/// Botão de filtro teal claro com menu ("Todo o período", "Sair agora").
class FiltroMenu<T> extends StatelessWidget {
  const FiltroMenu({
    super.key,
    required this.icone,
    required this.valor,
    required this.opcoes,
    required this.aoMudar,
  });

  final IconData icone;
  final T valor;
  final Map<T, String> opcoes;
  final ValueChanged<T> aoMudar;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      initialValue: valor,
      onSelected: aoMudar,
      position: PopupMenuPosition.under,
      itemBuilder: (_) => [
        for (final MapEntry(:key, :value) in opcoes.entries) PopupMenuItem(value: key, child: Text(value)),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: Cores.tealFundo,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Cores.teal),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, color: Cores.teal, size: 18),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                opcoes[valor]!,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: Cores.teal),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Symbols.expand_more_rounded, color: Cores.teal, size: 18),
          ],
        ),
      ),
    );
  }
}

/// Interruptor com X quando desligado, como nas configurações do protótipo.
class Alternador extends StatelessWidget {
  const Alternador({super.key, required this.valor, required this.aoMudar});

  final bool valor;
  final ValueChanged<bool> aoMudar;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: valor,
      onChanged: aoMudar,
      activeTrackColor: Cores.teal,
      inactiveTrackColor: Cores.tealFundo,
      inactiveThumbColor: Cores.textoSecundario,
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (estados) => estados.contains(WidgetState.selected) ? Cores.teal : Cores.textoSecundario,
      ),
      thumbIcon: WidgetStateProperty.resolveWith(
        (estados) => Icon(
          estados.contains(WidgetState.selected) ? Symbols.check_rounded : Symbols.close_rounded,
          color: estados.contains(WidgetState.selected) ? Cores.teal : Colors.white,
        ),
      ),
    );
  }
}

IconData iconeDoLocal(RotuloLocal rotulo) => switch (rotulo) {
      RotuloLocal.casa => Symbols.house_rounded,
      RotuloLocal.trabalho => Symbols.business_center_rounded,
      RotuloLocal.favorito => Symbols.star_rounded,
    };
