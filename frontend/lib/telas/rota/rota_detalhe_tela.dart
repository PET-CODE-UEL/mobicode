import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../dados/conta.dart';
import '../../dados/formatos.dart';
import '../../dados/modelos.dart';
import '../../dados/rede.dart';
import '../../tema.dart';
import '../../widgets/componentes.dart';
import '../../widgets/mapa.dart';
import '../../widgets/trilho.dart';
import 'buscar_rota_tela.dart';

sealed class _Etapa {}

class _Origem extends _Etapa {
  _Origem(this.local);
  final LocalSalvo local;
}

class _Destino extends _Etapa {
  _Destino(this.local);
  final LocalSalvo local;
}

class _Andar extends _Etapa {
  _Andar(this.trecho);
  final Caminhada trecho;
}

class _Troca extends _Etapa {}

class _Embarque extends _Etapa {
  _Embarque(this.onibus);
  final Onibus onibus;
}

class _Desca extends _Etapa {
  _Desca(this.onibus);
  final Onibus onibus;
}

/// Passo a passo da rota escolhida (rota-detalhes) e o trajeto em andamento (rota-indo).
/// O andamento é simulado: avança uma parada a cada 2 segundos.
class RotaDetalheTela extends StatefulWidget {
  const RotaDetalheTela({
    super.key,
    required this.rota,
    required this.origem,
    required this.destino,
    required this.saida,
    required this.preferencia,
  });

  final Rota rota;
  final LocalSalvo origem;
  final LocalSalvo destino;
  final Saida saida;
  final Preferencia preferencia;

  @override
  State<RotaDetalheTela> createState() => _RotaDetalheTelaState();
}

class _RotaDetalheTelaState extends State<RotaDetalheTela> {
  late final List<_Etapa> _etapas = [
    _Origem(widget.origem),
    for (final t in widget.rota.trechos) ...switch (t) {
      Caminhada() => [_Andar(t)],
      Baldeacao() => [_Troca()],
      Onibus() => [_Embarque(t), _Desca(t)],
    },
    _Destino(widget.destino),
  ];

  /// Índices dos embarques com a lista de paradas aberta.
  final _abertos = <int>{};
  Timer? _timer;

  /// null antes de iniciar o trajeto.
  int? _atual;
  var _parada = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _iniciar() {
    setState(() {
      _atual = 0;
      _parada = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _avancar());
  }

  void _avancar() {
    final atual = _atual!;
    final etapa = _etapas[atual];
    if (etapa is _Embarque && _parada < etapa.onibus.paradas.length) {
      setState(() {
        _abertos.add(atual);
        _parada++;
      });
      return;
    }
    if (atual == _etapas.length - 1) {
      _terminar();
      return;
    }
    setState(() {
      _atual = atual + 1;
      _parada = 0;
    });
  }

  Future<void> _terminar() async {
    _timer?.cancel();
    await mostrarPopup(
      context,
      titulo: 'Você chegou!',
      texto: 'Trajeto até ${widget.destino.nome} concluído em cerca de ${duracao(widget.rota.minutos)}.',
      acao: 'Voltar para o início',
      fecharTocandoFora: false,
    );
    if (mounted) _fecharBusca();
  }

  Future<void> _parar() async {
    final parar = await mostrarPopup(
      context,
      titulo: 'Parar trajeto?',
      texto: 'O acompanhamento da viagem até ${widget.destino.nome} vai ser encerrado.',
      acao: 'Sim, parar',
      voltar: 'Continuar viagem',
    );
    if (!parar || !mounted) return;
    _timer?.cancel();
    setState(() => _atual = null);
  }

  /// Fecha o detalhe e a busca de uma vez.
  void _fecharBusca() {
    Navigator.of(context)
      ..pop()
      ..pop();
  }

  @override
  Widget build(BuildContext context) {
    final andando = _atual != null;
    return Scaffold(
      body: MapaComFolha(
        imagem: 'assets/imagens/mapa-rota.jpg',
        alinhamento: const Alignment(0, -.6),
        tamanhoInicial: .7,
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
                      origem: _TextoFixo(widget.origem.nome),
                      destino: _TextoFixo(widget.destino.nome),
                    ),
                    if (!andando) ...[
                      const SizedBox(height: 12),
                      Botao('Iniciar trajeto', cor: Cores.teal, icone: Symbols.directions_rounded, aoTocar: _iniciar),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
        folha: (context, controller) => Column(
          children: [
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  const AlcaFolha(),
                  _cabecalhoFolha(),
                  Divider(height: 1, indent: 16, endIndent: 16, color: Cores.borda),
                  for (var i = 0; i < _etapas.length; i++) _etapa(i),
                ],
              ),
            ),
            if (andando)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Cores.superficie,
                  border: Border(top: BorderSide(color: Cores.borda)),
                ),
                child: Center(
                  child: OutlinedButton.icon(
                    onPressed: _parar,
                    icon: const Icon(Symbols.stop_circle_rounded, fill: 1),
                    label: const Text('Parar trajeto'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Cores.erro,
                      side: BorderSide(color: Cores.erro, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _cabecalhoFolha() {
    final onibus = widget.rota.onibus;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Voltar para as rotas',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Symbols.arrow_circle_left_rounded, size: 32, weight: 300, color: Cores.escuro),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < onibus.length; i++) ...[
                    if (i > 0) const Icon(Symbols.chevron_right_rounded, size: 18),
                    ChipLinha(onibus[i].linha, destaque: true, pequeno: true),
                  ],
                  const SizedBox(width: 10),
                  _Etiqueta(widget.saida == Saida.agora ? 'Saindo agora' : widget.saida.rotulo),
                  const SizedBox(width: 8),
                  _Etiqueta(widget.preferencia.rotulo),
                ],
              ),
            ),
          ),
          BotaoFechar(aoTocar: _fecharBusca),
        ],
      ),
    );
  }

  Widget _etapa(int i) {
    final etapa = _etapas[i];
    final atual = _atual;
    final passada = atual != null && i < atual;
    final aqui = atual == i;
    final corTexto = passada ? Cores.placeholder : Cores.texto;

    Widget avatarOu(Widget icone) => aqui ? const _Avatar() : icone;

    final (trilho, conteudo) = switch (etapa) {
      _Origem(:final local) => (
          Trilho(
            cima: Traco.nenhum,
            baixo: Traco.pontilhado,
            icone: avatarOu(_IconeRedondo(local.rotulo == RotuloLocal.casa ? Symbols.house_rounded : Symbols.my_location_rounded)),
          ),
          _Texto(titulo: local.nome, subtitulo: local.endereco, cor: corTexto, negrito: true),
        ),
      _Andar(:final trecho) => (
          Trilho(
            cima: Traco.pontilhado,
            baixo: Traco.pontilhado,
            icone: avatarOu(Icon(Symbols.directions_walk_rounded, color: Cores.teal, size: 30)),
          ),
          _Texto(
            rico: TextSpan(
              text: 'Ande ${trecho.metros}m até ',
              children: [TextSpan(text: trecho.ate, style: const TextStyle(fontWeight: FontWeight.w700))],
            ),
            subtitulo: 'Cerca de ${trecho.minutos}min',
            cor: corTexto,
            seta: true,
          ),
        ),
      _Troca() => (
          Trilho(
            cima: Traco.pontilhado,
            baixo: Traco.pontilhado,
            icone: avatarOu(Icon(Symbols.transfer_within_a_station_rounded, color: Cores.teal, size: 30)),
          ),
          _Texto(
            rico: const TextSpan(
              text: 'Baldeação; ',
              style: TextStyle(fontWeight: FontWeight.w600),
              children: [TextSpan(text: 'espere no mesmo ponto', style: TextStyle(fontWeight: FontWeight.w400))],
            ),
            cor: corTexto,
          ),
        ),
      _Embarque(:final onibus) => (
          Trilho(
            cima: Traco.pontilhado,
            baixo: Traco.solido,
            apagado: passada,
            icone: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: avatarOu(
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(color: Cores.teal, borderRadius: BorderRadius.circular(6)),
                    child: const Icon(Symbols.directions_bus_rounded, color: Colors.white, size: 26),
                  ),
                ),
              ),
            ),
          ),
          _conteudoEmbarque(i, onibus, passada: passada, aqui: aqui),
        ),
      _Desca(:final onibus) => (
          Trilho(cima: Traco.solido, baixo: Traco.pontilhado, marcador: true, apagado: passada),
          _Texto(
            rico: TextSpan(
              text: 'Desça em ',
              children: [TextSpan(text: onibus.desembarque, style: const TextStyle(fontWeight: FontWeight.w700))],
            ),
            cor: corTexto,
            seta: true,
          ),
        ),
      _Destino(:final local) => (
          Trilho(
            cima: Traco.pontilhado,
            baixo: Traco.nenhum,
            icone: avatarOu(Icon(Symbols.location_on_rounded, color: Cores.teal, fill: 1, size: 32)),
          ),
          _Texto(
            titulo: local.endereco == 'Londrina - PR' ? local.nome : '${local.nome} (${local.endereco})',
            cor: corTexto,
            negrito: true,
          ),
        ),
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 60, child: trilho),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                border: i == _etapas.length - 1 ? null : Border(bottom: BorderSide(color: Cores.borda)),
              ),
              child: conteudo,
            ),
          ),
        ],
      ),
    );
  }

  Widget _conteudoEmbarque(int i, Onibus onibus, {required bool passada, required bool aqui}) {
    final aberto = _abertos.contains(i);
    final cor = passada ? Cores.placeholder : Cores.texto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Transform.scale(scale: 1.15, child: ChipLinha(onibus.linha, destaque: true)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(linha(onibus.linha).nome, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cor)),
                        Text('Sentido ${onibus.sentido}', style: TextStyle(fontSize: 14, color: cor)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Chegadas previstas: ${onibus.chegadas.join(', ')}',
                style: TextStyle(fontSize: 13, color: Cores.placeholder),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: Cores.borda),
        InkWell(
          onTap: () => setState(() => aberto ? _abertos.remove(i) : _abertos.add(i)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 16),
            child: Row(
              children: [
                Text('Viaje ${onibus.paradas.length + 1} paradas', style: TextStyle(fontSize: 17, color: cor)),
                const SizedBox(width: 6),
                Icon(aberto ? Symbols.expand_less_rounded : Symbols.expand_more_rounded, size: 20, color: cor),
              ],
            ),
          ),
        ),
        if (aberto)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 4, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var p = 0; p < onibus.paradas.length; p++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text(
                      '${p + 1}. ${onibus.paradas[p]}',
                      style: TextStyle(
                        fontSize: 14,
                        color: passada || (aqui && p < _parada - 1) ? Cores.placeholder : Cores.textoSecundario,
                        fontWeight: aqui && p == _parada - 1 ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    text: 'Destino: ',
                    children: [TextSpan(text: onibus.desembarque, style: const TextStyle(fontWeight: FontWeight.w700))],
                  ),
                  style: TextStyle(fontSize: 17, color: cor),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Texto extends StatelessWidget {
  const _Texto({this.titulo, this.rico, this.subtitulo, required this.cor, this.negrito = false, this.seta = false});

  final String? titulo;
  final TextSpan? rico;
  final String? subtitulo;
  final Color cor;
  final bool negrito;
  final bool seta;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 0, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text.rich(
                  rico ?? TextSpan(text: titulo),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 17, color: cor, fontWeight: negrito ? FontWeight.w700 : FontWeight.w400),
                ),
                if (subtitulo != null)
                  Text(subtitulo!, style: TextStyle(fontSize: 13, color: cor == Cores.texto ? Cores.textoSecundario : cor)),
              ],
            ),
          ),
          if (seta) Icon(Symbols.chevron_right_rounded, color: Cores.textoSecundario),
        ],
      ),
    );
  }
}

class _TextoFixo extends StatelessWidget {
  const _TextoFixo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Text(texto, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18)),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Cores.textoSecundario),
      ),
      child: Text(texto, style: TextStyle(fontSize: 12, color: Cores.textoSecundario)),
    );
  }
}

class _IconeRedondo extends StatelessWidget {
  const _IconeRedondo(this.icone);

  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(color: Cores.tealFundo, shape: BoxShape.circle),
      child: Icon(icone, color: Cores.teal, size: 24, weight: 300),
    );
  }
}

/// Seta ou mascote, conforme a preferência "Estilo de avatar no mapa".
class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) {
    final mascote = conta.avatar.value == AvatarMapa.mascote;
    return SvgPicture.asset(
      mascote ? 'assets/icones/avatar-mascote.svg' : 'assets/icones/avatar-seta.svg',
      height: mascote ? 46 : 34,
    );
  }
}
