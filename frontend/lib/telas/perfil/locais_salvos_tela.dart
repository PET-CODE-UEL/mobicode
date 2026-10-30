import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../dados/conta.dart';
import '../../dados/modelos.dart';
import '../../navegacao.dart';
import '../../tema.dart';
import '../../widgets/campo.dart';
import '../../widgets/componentes.dart';

/// Casa, Trabalho e favoritos (locais-salvos).
class LocaisSalvosTela extends StatelessWidget {
  const LocaisSalvosTela({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Cabecalho('Locais salvos'),
      body: SignalBuilder(
        builder: (context) {
          final locais = conta.locais.value;
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 24, 12, 24),
            children: [
              Caixa(
                children: [
                  for (final rotulo in [RotuloLocal.casa, RotuloLocal.trabalho])
                    if (!locais.any((l) => l.rotulo == rotulo))
                      _Adicionar(
                        rotulo == RotuloLocal.casa ? 'Adicionar Casa' : 'Adicionar Trabalho',
                        aoTocar: () => abrir(context, LocalFormTela(rotulo: rotulo)),
                      ),
                  for (final l in locais)
                    ItemLista(
                      inicio: Icon(iconeDoLocal(l.rotulo), color: Cores.teal, size: 28, weight: 300),
                      titulo: l.nome,
                      corTitulo: Cores.tealEscuro,
                      subtitulo: l.endereco,
                      fim: 'Editar',
                      aoTocar: () => abrir(context, LocalFormTela(rotulo: l.rotulo, local: l)),
                    ),
                  _Adicionar(
                    'Adicionar local favorito',
                    aoTocar: () => abrir(context, const LocalFormTela(rotulo: RotuloLocal.favorito)),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Adicionar extends StatelessWidget {
  const _Adicionar(this.texto, {required this.aoTocar});

  final String texto;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
        child: Row(
          children: [
            const Icon(Symbols.add_circle_rounded, size: 26, weight: 300),
            const SizedBox(width: 12),
            Text(texto, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

/// Adiciona ou edita um local (adicionar-local). Casa e Trabalho não têm apelido.
class LocalFormTela extends StatefulWidget {
  const LocalFormTela({super.key, required this.rotulo, this.local});

  final RotuloLocal rotulo;
  final LocalSalvo? local;

  @override
  State<LocalFormTela> createState() => _LocalFormTelaState();
}

class _LocalFormTelaState extends State<LocalFormTela> {
  final _form = GlobalKey<FormState>();
  late final _endereco = TextEditingController(text: widget.local?.endereco);
  late final _apelido = TextEditingController(
    text: widget.rotulo == RotuloLocal.favorito ? widget.local?.nome : null,
  );

  @override
  void dispose() {
    _endereco.dispose();
    _apelido.dispose();
    super.dispose();
  }

  void _salvar() {
    if (!_form.currentState!.validate()) return;
    final endereco = _endereco.text.trim();
    final nome = switch (widget.rotulo) {
      RotuloLocal.casa => 'Casa',
      RotuloLocal.trabalho => 'Trabalho',
      RotuloLocal.favorito => _apelido.text.trim().isEmpty ? endereco : _apelido.text.trim(),
    };
    conta.salvarLocal(
      LocalSalvo(rotulo: widget.rotulo, nome: nome, endereco: endereco, minutos: widget.local?.minutos ?? 30),
      substituir: widget.local,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final favorito = widget.rotulo == RotuloLocal.favorito;
    return Scaffold(
      appBar: const Cabecalho('Locais salvos'),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
          children: [
            Caixa(
              divisorias: false,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              children: [
                if (!favorito) ...[
                  Text(
                    widget.rotulo == RotuloLocal.casa ? 'Casa' : 'Trabalho',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Cores.tealEscuro),
                  ),
                  const SizedBox(height: 12),
                ],
                Campo(
                  rotulo: 'Endereço',
                  dica: 'Digite o endereço',
                  controller: _endereco,
                  validator: (v) => (v ?? '').trim().isEmpty ? 'Informe o endereço' : null,
                ),
                if (favorito) ...[
                  const SizedBox(height: 16),
                  Campo(rotulo: 'Apelido (opcional)', dica: 'ex.: escola, casa da mãe', controller: _apelido),
                ],
                const SizedBox(height: 20),
                Botao('Salvar local', iconeFinal: Symbols.chevron_right_rounded, altura: 44, aoTocar: _salvar),
              ],
            ),
            if (widget.local != null)
              TextButton.icon(
                onPressed: () {
                  conta.removerLocal(widget.local!);
                  Navigator.of(context).pop();
                },
                style: TextButton.styleFrom(foregroundColor: Cores.erro),
                icon: const Icon(Symbols.delete_rounded),
                label: const Text('Remover local'),
              ),
          ],
        ),
      ),
    );
  }
}
