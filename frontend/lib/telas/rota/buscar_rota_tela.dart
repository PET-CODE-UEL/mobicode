import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../dados/conta.dart';
import '../../dados/formatos.dart';
import '../../dados/modelos.dart';
import '../../dados/rede.dart';
import '../../tema.dart';
import '../../widgets/componentes.dart';
import '../../widgets/mapa.dart';
import 'rota_detalhe_tela.dart';

enum Saida {
  agora('Sair agora'),
  depois('Sair às 18:00'),
  chegar('Chegar às 18:00');

  const Saida(this.rotulo);

  final String rotulo;
}

enum Preferencia {
  menosTrocas('Menos trocas'),
  maisRapido('Mais rápido'),
  menosCaminhada('Menos caminhada');

  const Preferencia(this.rotulo);

  final String rotulo;
}

enum _Campo { origem, destino }

const _localizacaoAtual = LocalSalvo(
  rotulo: RotuloLocal.favorito,
  nome: 'Localização atual',
  endereco: 'Rua das Azaleias, 121',
);

/// Origem, destino, sugestões e as rotas encontradas (buscar-rota01 a 03). O cálculo da rota
/// é simulado: qualquer par de locais devolve as mesmas três opções.
class BuscarRotaTela extends StatefulWidget {
  const BuscarRotaTela({super.key, this.origem, this.destino});

  final LocalSalvo? origem;
  final LocalSalvo? destino;

  @override
  State<BuscarRotaTela> createState() => _BuscarRotaTelaState();
}

class _BuscarRotaTelaState extends State<BuscarRotaTela> {
  final _textoOrigem = TextEditingController();
  final _textoDestino = TextEditingController();
  final _focoOrigem = FocusNode();
  final _focoDestino = FocusNode();
  LocalSalvo? _origem;
  LocalSalvo? _destino;
  var _campo = _Campo.origem;
  var _saida = Saida.agora;
  var _preferencia = Preferencia.menosTrocas;
  List<Rota>? _rotas;

  @override
  void initState() {
    super.initState();
    _origem = widget.origem ?? (widget.destino != null ? conta.local(RotuloLocal.casa) ?? _localizacaoAtual : null);
    _destino = widget.destino;
    _textoOrigem.text = _origem?.nome ?? '';
    _textoDestino.text = _destino?.nome ?? '';
    _campo = _origem == null ? _Campo.origem : _Campo.destino;
    _focoOrigem.addListener(() {
      if (_focoOrigem.hasFocus) setState(() => _campo = _Campo.origem);
    });
    _focoDestino.addListener(() {
      if (_focoDestino.hasFocus) setState(() => _campo = _Campo.destino);
    });
  }

  @override
  void dispose() {
    _textoOrigem.dispose();
    _textoDestino.dispose();
    _focoOrigem.dispose();
    _focoDestino.dispose();
    super.dispose();
  }

  void _escolher(LocalSalvo local) {
    setState(() {
      _rotas = null;
      if (_campo == _Campo.origem) {
        _origem = local;
        _textoOrigem.text = local.nome;
        _campo = _Campo.destino;
      } else {
        _destino = local;
        _textoDestino.text = local.nome;
      }
    });
    FocusScope.of(context).unfocus();
  }

  /// Texto digitado e confirmado com Enter vira um endereço avulso.
  void _digitado(String texto, _Campo campo) {
    if (texto.trim().isEmpty) return;
    setState(() => _campo = campo);
    _escolher(LocalSalvo(rotulo: RotuloLocal.favorito, nome: texto.trim(), endereco: 'Londrina - PR'));
  }

  void _inverter() {
    setState(() {
      final origem = _origem;
      _origem = _destino;
      _destino = origem;
      _textoOrigem.text = _origem?.nome ?? '';
      _textoDestino.text = _destino?.nome ?? '';
      _rotas = null;
    });
  }

  void _procurar() {
    final destino = _destino!;
    final rotas = rotasSimuladas(destino.endereco == 'Londrina - PR' ? destino.nome : destino.endereco);
    rotas.sort(switch (_preferencia) {
      Preferencia.menosTrocas => (a, b) => a.onibus.length.compareTo(b.onibus.length),
      Preferencia.maisRapido => (a, b) => a.minutos.compareTo(b.minutos),
      Preferencia.menosCaminhada => (a, b) => _caminhada(a).compareTo(_caminhada(b)),
    });
    setState(() => _rotas = rotas);
  }

  int _caminhada(Rota r) => r.trechos.whereType<Caminhada>().fold(0, (soma, c) => soma + c.metros);

  @override
  Widget build(BuildContext context) {
    final prontos = _origem != null && _destino != null;
    final rotas = _rotas;
    return Scaffold(
      body: MapaComFolha(
        imagem: 'assets/imagens/mapa-rota.jpg',
        alinhamento: const Alignment(0, -.3),
        tamanhoInicial: rotas == null ? .66 : .5,
        sobreMapa: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  children: [
                    CartaoOrigemDestino(
                      origem: TextField(
                        controller: _textoOrigem,
                        focusNode: _focoOrigem,
                        onChanged: (_) => setState(() => _rotas = null),
                        onSubmitted: (t) => _digitado(t, _Campo.origem),
                        decoration: _decoracao('De onde vai sair?'),
                        style: _estiloCampo,
                      ),
                      destino: TextField(
                        controller: _textoDestino,
                        focusNode: _focoDestino,
                        onChanged: (_) => setState(() => _rotas = null),
                        onSubmitted: (t) => _digitado(t, _Campo.destino),
                        decoration: _decoracao('Para onde vai?'),
                        style: _estiloCampo,
                      ),
                      aoInverter: _inverter,
                    ),
                    if (prontos && rotas == null) ...[
                      const SizedBox(height: 12),
                      Botao('Procurar rotas', cor: Cores.teal, icone: Symbols.near_me_rounded, aoTocar: _procurar),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
        folha: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const AlcaFolha(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: FiltroMenu<Saida>(
                            icone: Symbols.calendar_clock_rounded,
                            valor: _saida,
                            opcoes: {for (final s in Saida.values) s: s.rotulo},
                            aoMudar: (s) => setState(() => _saida = s),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: FiltroMenu<Preferencia>(
                            icone: Symbols.filter_list_rounded,
                            valor: _preferencia,
                            opcoes: {for (final p in Preferencia.values) p: p.rotulo},
                            aoMudar: (p) {
                              setState(() => _preferencia = p);
                              if (_rotas != null) _procurar();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  BotaoFechar(aoTocar: () => Navigator.of(context).maybePop()),
                ],
              ),
            ),
            if (rotas == null) ..._sugestoes() else ..._opcoes(rotas),
          ],
        ),
      ),
    );
  }

  List<Widget> _sugestoes() {
    final termo = (_campo == _Campo.origem ? _textoOrigem : _textoDestino).text.trim().toLowerCase();
    bool combina(LocalSalvo l) =>
        termo.isEmpty || l.nome.toLowerCase().contains(termo) || l.endereco.toLowerCase().contains(termo);
    // Se o campo já mostra o local escolhido, lista tudo
    final escolhido = _campo == _Campo.origem ? _origem : _destino;
    final filtrar = escolhido == null || escolhido.nome.toLowerCase() != termo;
    return [
      InkWell(
        onTap: () => _escolher(_localizacaoAtual),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Row(
            children: [
              Icon(Symbols.my_location_rounded, color: Cores.teal),
              SizedBox(width: 12),
              Text(
                'Usar localização atual',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Cores.tealEscuro),
              ),
            ],
          ),
        ),
      ),
      Divider(height: 1, indent: 16, endIndent: 16, color: Cores.borda),
      SignalBuilder(
        builder: (context) => Column(
          children: [
            for (final l in [...conta.locais.value, ...locaisRecentes])
              if (!filtrar || combina(l)) ...[
                ItemLista(
                  inicio: conta.locais.value.contains(l)
                      ? Icon(iconeDoLocal(l.rotulo), color: Cores.teal, size: 26, weight: 300)
                      : null,
                  titulo: l.nome,
                  corTitulo: conta.locais.value.contains(l) ? Cores.tealEscuro : Cores.texto,
                  subtitulo: l.endereco,
                  fim: duracao(l.minutos),
                  aoTocar: () => _escolher(l),
                ),
                Divider(height: 1, indent: 16, endIndent: 16, color: Cores.borda),
              ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _opcoes(List<Rota> rotas) => [
    for (final r in rotas) ...[
      InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RotaDetalheTela(
              rota: r,
              origem: _origem!,
              destino: _destino!,
              saida: _saida,
              preferencia: _preferencia,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 8, 18),
          child: Row(
            children: [
              Expanded(child: ResumoRota(r)),
              Text(duracao(r.minutos), style: TextStyle(fontSize: 17, color: Cores.texto)),
              Icon(Symbols.chevron_right_rounded, color: Cores.textoSecundario),
            ],
          ),
        ),
      ),
      Divider(height: 1, indent: 16, endIndent: 16, color: Cores.borda),
    ],
  ];

  static final _estiloCampo = TextStyle(fontSize: 18, color: Cores.texto);

  static InputDecoration _decoracao(String dica) => InputDecoration(
    hintText: dica,
    hintStyle: TextStyle(fontSize: 18, color: Cores.placeholder, fontWeight: FontWeight.w300),
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    contentPadding: const EdgeInsets.symmetric(vertical: 12),
  );
}

/// Ícones dos trechos em sequência: pessoa andando, número das linhas, pessoa andando.
class ResumoRota extends StatelessWidget {
  const ResumoRota(this.rota, {super.key});

  final Rota rota;

  @override
  Widget build(BuildContext context) {
    final itens = <Widget>[];
    for (final t in rota.trechos) {
      final item = switch (t) {
        Caminhada(:final minutos) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Symbols.directions_walk_rounded, size: 22),
            Text('$minutos min', style: TextStyle(fontSize: 12, color: Cores.textoSecundario)),
          ],
        ),
        Onibus(:final linha) => ChipLinha(linha, destaque: true, pequeno: true),
        Baldeacao() => null,
      };
      if (item == null) continue;
      if (itens.isNotEmpty) {
        itens.add(Icon(Symbols.chevron_right_rounded, size: 18, color: Cores.textoSecundario));
      }
      itens.add(item);
    }
    return Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 2, runSpacing: 6, children: itens);
  }
}

/// Cartão branco do topo com origem e destino ligados por pontinhos e o botão de inverter.
class CartaoOrigemDestino extends StatelessWidget {
  const CartaoOrigemDestino({super.key, required this.origem, required this.destino, this.aoInverter});

  final Widget origem;
  final Widget destino;
  final VoidCallback? aoInverter;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          Column(
            children: [
              Icon(Symbols.radio_button_checked_rounded, color: Cores.laranja, size: 20),
              SizedBox(height: 4),
              _Pontinhos(),
              SizedBox(height: 4),
              Icon(Symbols.location_on_rounded, color: Cores.teal, size: 22, fill: 1),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [
                origem,
                Divider(height: 1, color: Cores.borda),
                destino,
              ],
            ),
          ),
          IconButton(
            tooltip: 'Inverter origem e destino',
            onPressed: aoInverter,
            icon: Icon(Symbols.swap_vert_rounded, color: Cores.teal),
            style: IconButton.styleFrom(side: BorderSide(color: Cores.teal, width: 1.5)),
          ),
        ],
      ),
    );
  }
}

class _Pontinhos extends StatelessWidget {
  const _Pontinhos();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            width: 4,
            height: 4,
            decoration: BoxDecoration(color: Cores.borda, shape: BoxShape.circle),
          ),
      ],
    );
  }
}
