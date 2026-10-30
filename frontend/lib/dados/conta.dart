import 'package:signals/signals_flutter.dart';

import '../api/api.dart';
import '../auth/sessao.dart';
import '../navegacao.dart';
import 'modelos.dart';

/// Dados da conta logada que o backend ainda não serve. Vivem só em memória: são
/// preenchidos ao entrar e apagados ao sair (ver o effect em main.dart).
final conta = ContaSimulada();

class ContaSimulada {
  final perfil = signal<Perfil?>(null);
  final responsavel = signal<Responsavel?>(null);
  final cartoes = signal<List<Cartao>>([]);
  final movimentos = signal<List<Movimento>>([]);
  final linhasSalvas = signal<List<String>>([]);
  final pontosSalvos = signal<List<int>>([]);
  final locais = signal<List<LocalSalvo>>([]);

  // Preferências (tabela preferencia)
  final notificacoes = signal(false);
  final modoEscuro = signal(false);
  final reduzirAnimacoes = signal(false);
  final avatar = signal(AvatarMapa.mascote);
  final ordemHome = signal<List<BlocoHome>>(BlocoHome.values);
  final ocultosHome = signal<Set<BlocoHome>>({});

  /// Tipos de documento_passe já enviados.
  final documentosEnviados = signal<Set<String>>({});
  final ultimaSolicitacao = signal<SolicitacaoPasse?>(null);

  /// Do aparelho, não da conta: sobrevive ao sair.
  final nfcAtivo = signal(false);

  late final creditosTotais = computed(() => cartoes.value.fold(0, (soma, c) => soma + c.creditos));

  void entrar(Usuario usuario) {
    final hoje = DateTime.now();
    // O que o seed do backend grava para o usuário de teste
    final teste = usuario.email == 'petcode@mobicode.dev';
    batch(() {
      perfil.value = Perfil(
        nomeCompleto: usuario.nomeCompleto,
        email: usuario.email,
        celular: usuario.celular,
        cpf: teste ? '00000000191' : '',
        rg: teste ? '12.345.678-9' : '',
        nascimento: teste ? DateTime(2000) : null,
        cep: teste ? '86057970' : '',
        endereco: teste ? 'Rod. Celso Garcia Cid, PR-445, Km 380' : '',
      );
      cartoes.value = [
        Cartao(numero: '384756', tipo: TipoCartao.integral, saldoReais: 65.00),
        Cartao(numero: '123456', tipo: TipoCartao.estudante, saldoReais: 19.50, isencao: 'PARCIAL'),
      ];
      movimentos.value = [
        for (final (dias, tipo, creditos) in const [
          (240, TipoCartao.integral, 10),
          (239, TipoCartao.integral, 2),
          (210, TipoCartao.estudante, 2),
          (182, TipoCartao.integral, 3),
          (130, TipoCartao.estudante, 8),
          (128, TipoCartao.estudante, 5),
          (82, TipoCartao.integral, 1),
          (44, TipoCartao.estudante, 3),
          (19, TipoCartao.integral, 4),
          (6, TipoCartao.integral, 5),
        ])
          Movimento(
            data: hoje.subtract(Duration(days: dias)),
            tipo: tipo,
            creditos: creditos,
            valor: creditos * tipo.tarifa,
          ),
      ];
      linhasSalvas.value = ['123', '305', '789', '147', '456', '258'];
      pontosSalvos.value = [6, 7, 8];
      locais.value = const [
        LocalSalvo(rotulo: RotuloLocal.casa, nome: 'Casa', endereco: 'Rua das Azaleias, 121', minutos: 1),
        LocalSalvo(rotulo: RotuloLocal.trabalho, nome: 'Trabalho', endereco: 'Rua Pernambuco, 720', minutos: 40),
        LocalSalvo(rotulo: RotuloLocal.favorito, nome: 'Terminal Central', endereco: 'Londrina - PR', minutos: 55),
        LocalSalvo(
          rotulo: RotuloLocal.favorito,
          nome: 'Shopping Cidade Londres',
          endereco: 'Rodovia dos Imigrantes, 320',
          minutos: 28,
        ),
      ];
    });
  }

  void sair() {
    batch(() {
      perfil.value = null;
      responsavel.value = null;
      documentosEnviados.value = {};
      ultimaSolicitacao.value = null;
      cartoes.value = [];
      movimentos.value = [];
      linhasSalvas.value = [];
      pontosSalvos.value = [];
      locais.value = [];
      notificacoes.value = false;
      modoEscuro.value = false;
      reduzirAnimacoes.value = false;
      avatar.value = AvatarMapa.mascote;
      ordemHome.value = BlocoHome.values;
      ocultosHome.value = {};
    });
  }

  void alternarLinha(String codigo) {
    final atual = linhasSalvas.value;
    linhasSalvas.value = atual.contains(codigo) ? [...atual.where((c) => c != codigo)] : [...atual, codigo];
  }

  void alternarPonto(int id) {
    final atual = pontosSalvos.value;
    pontosSalvos.value = atual.contains(id) ? [...atual.where((p) => p != id)] : [...atual, id];
  }

  /// Soma os créditos pagos e registra no histórico de compras.
  void recarregar(Cartao cartao, int creditos) {
    final valor = creditos * cartao.tipo.tarifa;
    cartao.saldoReais += valor;
    batch(() {
      cartoes.value = [...cartoes.value];
      movimentos.value = [
        ...movimentos.value,
        Movimento(data: DateTime.now(), tipo: cartao.tipo, creditos: creditos, valor: valor),
      ];
    });
  }

  /// Desconta uma passagem. Falso se não há saldo.
  bool usar(Cartao cartao) {
    if (cartao.creditos < 1) return false;
    cartao.saldoReais -= cartao.tipo.tarifa;
    cartoes.value = [...cartoes.value];
    return true;
  }

  /// Casa e Trabalho são únicos por conta (índices idx_local_casa e idx_local_trabalho).
  void salvarLocal(LocalSalvo novo, {LocalSalvo? substituir}) {
    final lista = [...locais.value];
    final indice = substituir == null ? -1 : lista.indexOf(substituir);
    if (indice >= 0) {
      lista[indice] = novo;
    } else {
      lista.add(novo);
    }
    locais.value = lista;
  }

  void removerLocal(LocalSalvo local) => locais.value = [...locais.value.where((l) => l != local)];

  LocalSalvo? local(RotuloLocal rotulo) => locais.value.where((l) => l.rotulo == rotulo).firstOrNull;
}

/// Carrega a conta simulada quando a sessão entra e limpa quando sai. Chamado uma vez em main().
void sincronizarContaComSessao() {
  effect(() {
    final estado = sessao.estado.value;
    // Só o estado dispara; a atualização do usuário não pode recarregar a conta
    untracked(() {
      if (estado == EstadoSessao.logado) {
        if (conta.perfil.value == null) conta.entrar(sessao.usuario.value!);
      } else {
        conta.sair();
        abaAtual.value = Aba.inicio;
      }
    });
  });
}
