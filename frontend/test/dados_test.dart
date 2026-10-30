import 'package:flutter_test/flutter_test.dart';

import 'package:mobicode/dados/conta.dart';
import 'package:mobicode/dados/formatos.dart';
import 'package:mobicode/dados/modelos.dart';
import 'package:mobicode/dados/rede.dart';

void main() {
  group('formatos', () {
    test('reais', () {
      expect(reais(33.75), r'R$ 33,75');
      expect(reais(1234.5), r'R$ 1.234,50');
    });

    test('distância e duração', () {
      expect(distancia(250), '250m');
      expect(distancia(1100), '1,1km');
      expect(distancia(2000), '2km');
      expect(duracao(42), '42 min');
      expect(duracao(70), '1h 10 min');
      expect(duracao(120), '2h');
    });
  });

  group('cartão', () {
    test('créditos são o piso do saldo pela tarifa', () {
      expect(Cartao(numero: '1', tipo: TipoCartao.integral, saldoReais: 65).creditos, 10);
      expect(Cartao(numero: '2', tipo: TipoCartao.integral, saldoReais: 12.99).creditos, 1);
      expect(Cartao(numero: '3', tipo: TipoCartao.estudante, saldoReais: 19.50).creditos, 6);
    });

    test('recarga soma créditos e entra no histórico; uso desconta um', () {
      final conta = ContaSimulada();
      final cartao = Cartao(numero: '9', tipo: TipoCartao.integral, saldoReais: 0);
      conta.cartoes.value = [cartao];

      expect(conta.usar(cartao), isFalse);
      conta.recarregar(cartao, 5);
      expect(cartao.creditos, 5);
      expect(conta.movimentos.value.single.valor, 5 * TipoCartao.integral.tarifa);
      expect(conta.usar(cartao), isTrue);
      expect(cartao.creditos, 4);
    });
  });

  group('rede', () {
    test('próximo ônibus chega dentro de um intervalo da linha', () {
      final agora = DateTime(2026, 9, 28, 14, 37);
      for (final l in linhas) {
        final min = minutosAteChegada(l, pontoMaisProximo(l).id, agora);
        expect(min, inInclusiveRange(0, l.intervaloMin), reason: 'linha ${l.codigo}');
      }
    });

    test('as três rotas simuladas somam 42 min, 1h10 e 2h20', () {
      expect([for (final r in rotasSimuladas('Destino')) r.minutos], [42, 70, 140]);
    });

    test('idade conta o aniversário', () {
      expect(idade(DateTime(2012, 5, 10), DateTime(2026, 5, 9)), 13);
      expect(idade(DateTime(2012, 5, 10), DateTime(2026, 5, 10)), 14);
    });
  });
}
