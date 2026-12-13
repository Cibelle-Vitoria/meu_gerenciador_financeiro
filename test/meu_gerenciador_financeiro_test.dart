import 'package:meu_gerenciador_financeiro/meu_gerenciador_financeiro.dart';
import 'package:test/test.dart';

void main() {
  group('converterValor', () {
    test('aceita vírgula e ponto', () {
      expect(converterValor('130,50'), 130.5);
      expect(converterValor('130.5'), 130.5);
      expect(converterValor(' 650 '), 650.0);
    });

    test('recusa negativo, letra, zero, vazio e 3 casas', () {
      for (final entrada in ['-10', 'abc', '0', '', '10,999']) {
        expect(() => converterValor(entrada), throwsFormatException);
      }
    });

    test('recusa número que vira infinito', () {
      expect(() => converterValor('9' * 400), throwsFormatException);
    });
  });

  test('formatarReal usa o padrão brasileiro', () {
    expect(formatarReal(4350), 'R\$ 4.350,00');
    expect(formatarReal(1234567.8), 'R\$ 1.234.567,80');
    expect(formatarReal(-650.5), '-R\$ 650,50');
  });

  group('FinanceiroService', () {
    late FinanceiroService servico;

    setUp(() {
      servico = FinanceiroService();
      servico.registrar(
        descricao: 'Salário',
        valor: 5000,
        tipo: TipoMovimentacao.receita,
        categoria: 'salário',
      );
      servico.registrar(
        descricao: 'Conta de energia',
        valor: 650,
        tipo: TipoMovimentacao.despesa,
        categoria: 'contas',
      );
      servico.registrar(
        descricao: 'Lanche',
        valor: 130,
        tipo: TipoMovimentacao.despesa,
        categoria: 'alimentação',
      );
    });

    test('gera IDs únicos e calcula os totais', () {
      expect(servico.movimentacoes.map((m) => m.id).toList(), [1, 2, 3]);
      expect(servico.totalReceitas, 5000);
      expect(servico.totalDespesas, 780);
      expect(servico.saldo, 4220);
    });

    test('filtra por tipo e por categoria', () {
      expect(servico.filtrarPorTipo(TipoMovimentacao.despesa).length, 2);
      expect(
        servico.filtrarPorCategoria('CONTAS').single.descricao,
        'Conta de energia',
      );
    });

    test('remover atualiza o resumo', () async {
      servico.remover(3);
      final resumo = await servico.carregarResumo(atraso: Duration.zero);
      expect(resumo.totalDespesas, 650);
      expect(resumo.gastosPorCategoria, {'Contas': 650.0});
      expect(resumo.categoriaComMaisGastos?.key, 'Contas');
    });

    test('ID removido não volta a ser usado', () {
      servico.remover(3);
      final nova = servico.registrar(
        descricao: 'Feira',
        valor: 85,
        tipo: TipoMovimentacao.despesa,
        categoria: 'mercado',
      );
      expect(nova.id, 4);
    });

    test('ID inexistente lança FinanceiroException', () {
      expect(() => servico.remover(99), throwsA(isA<FinanceiroException>()));
    });
  });
}
