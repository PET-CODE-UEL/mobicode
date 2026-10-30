import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:signals/signals_flutter.dart';

import '../../auth/sessao.dart';
import '../../dados/conta.dart';
import '../../dados/modelos.dart';
import '../../navegacao.dart';
import '../../tema.dart';
import '../../widgets/componentes.dart';
import 'ajuda.dart';
import 'editar_informacoes_tela.dart';
import 'locais_salvos_tela.dart';
import 'mudar_senha_tela.dart';
import 'reorganizar_home_tela.dart';

class PerfilTela extends StatelessWidget {
  const PerfilTela({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Cabecalho('Perfil'),
      body: SignalBuilder(
        builder: (context) {
          final perfil = conta.perfil.value;
          final logado = perfil != null;
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 24, 12, 28),
            children: [
              Caixa(
                padding: const EdgeInsets.all(12),
                children: [
                  Row(
                    children: [
                      Container(
                        width: 94,
                        height: 125,
                        decoration: BoxDecoration(color: Cores.tealFundo, borderRadius: BorderRadius.circular(8)),
                        child: Icon(Symbols.person_rounded, size: 64, color: Cores.teal, fill: 1),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              perfil?.nomeCompleto ?? 'Visitante',
                              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                            ),
                            Text(
                              perfil?.email ?? 'Você está usando o app sem login',
                              style: TextStyle(fontSize: 16, color: Cores.textoSecundario),
                            ),
                            if (!logado) ...[
                              const SizedBox(height: 10),
                              FilledButton(
                                onPressed: sessao.sair,
                                style: FilledButton.styleFrom(
                                  backgroundColor: Cores.laranja,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text('Entrar ou criar conta'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (logado) ...[
                const _Titulo('Informações pessoais'),
                Caixa(
                  children: [
                    _Opcao('Editar informações pessoais', aoTocar: () => abrir(context, const EditarInformacoesTela())),
                    _Opcao('Mudar senha', aoTocar: () => abrir(context, const MudarSenhaTela())),
                  ],
                ),
                const _Titulo('Configurações do aplicativo'),
                Caixa(
                  children: [
                    _Opcao('Organizar página inicial', aoTocar: () => abrir(context, const ReorganizarHomeTela())),
                    _Opcao('Locais salvos', aoTocar: () => abrir(context, const LocaisSalvosTela())),
                    _Opcao(
                      'Notificações',
                      fim: Alternador(
                        valor: conta.notificacoes.value,
                        aoMudar: (v) {
                          conta.notificacoes.value = v;
                          avisar(context, v ? 'Notificações ativadas' : 'Notificações desativadas');
                        },
                      ),
                    ),
                    _Opcao(
                      'Modo Escuro',
                      fim: Alternador(
                        valor: conta.modoEscuro.value,
                        aoMudar: (v) {
                          conta.modoEscuro.value = v;
                          reconstruirTudo();
                        },
                      ),
                    ),
                    _Opcao(
                      'Estilo de avatar no mapa',
                      fim: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _OpcaoAvatar(AvatarMapa.seta, 'assets/icones/avatar-seta.svg', 30, conta.avatar.value),
                          const SizedBox(width: 10),
                          _OpcaoAvatar(AvatarMapa.mascote, 'assets/icones/avatar-mascote.svg', 48, conta.avatar.value),
                        ],
                      ),
                    ),
                    _Opcao(
                      'Diminuir animações',
                      fim: Alternador(
                        valor: conta.reduzirAnimacoes.value,
                        aoMudar: (v) => conta.reduzirAnimacoes.value = v,
                      ),
                    ),
                  ],
                ),
              ],
              const _Titulo('Ajuda'),
              Caixa(
                children: [
                  _Opcao('Perguntas frequentes', aoTocar: () => mostrarPerguntasFrequentes(context)),
                  _Opcao('Relatar um problema', aoTocar: () => relatarProblema(context)),
                ],
              ),
              if (logado) ...[
                const SizedBox(height: 24),
                BotaoContorno('Sair da conta', icone: Symbols.logout_rounded, aoTocar: sessao.sair),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
      child: Text(texto, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
    );
  }
}

/// Linha de configuração: texto e, à direita, uma seta ou um controle.
class _Opcao extends StatelessWidget {
  const _Opcao(this.texto, {this.aoTocar, this.fim});

  final String texto;
  final VoidCallback? aoTocar;
  final Widget? fim;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Cores.superficie,
      child: InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, fim == null ? 16 : 8, 12, fim == null ? 16 : 8),
          child: Row(
            children: [
              Expanded(child: Text(texto, style: TextStyle(fontSize: 16, color: Cores.texto))),
              fim ?? Icon(Symbols.chevron_right_rounded, color: Cores.textoSecundario),
            ],
          ),
        ),
      ),
    );
  }
}

class _OpcaoAvatar extends StatelessWidget {
  const _OpcaoAvatar(this.avatar, this.arquivo, this.altura, this.atual);

  final AvatarMapa avatar;
  final String arquivo;
  final double altura;

  /// Lido pelo SignalBuilder do pai, para esta opção redesenhar quando a escolha muda.
  final AvatarMapa atual;

  @override
  Widget build(BuildContext context) {
    final escolhido = atual == avatar;
    return Semantics(
      selected: escolhido,
      label: avatar == AvatarMapa.seta ? 'Seta' : 'Mascote',
      child: InkWell(
        onTap: () => conta.avatar.value = avatar,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: escolhido ? Cores.tealFundo : null,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: escolhido ? Cores.teal : Colors.transparent, width: 1.5),
          ),
          child: SvgPicture.asset(arquivo, height: altura),
        ),
      ),
    );
  }
}
