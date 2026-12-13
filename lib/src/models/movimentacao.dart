import '../utils/formatacao.dart';

/// Os dois tipos possíveis. O enum fecha a lista: um erro de digitação
/// como TipoMovimentacao.receitaa vira erro no editor, antes de rodar.
enum TipoMovimentacao {
  receita('Receita'),
  despesa('Despesa');

  final String rotulo;
  const TipoMovimentacao(this.rotulo);
}

class Movimentacao {
  final int id;
  final String descricao;
  final double valor; // sempre positivo; o tipo diz se entra ou sai
  final TipoMovimentacao tipo;
  final String categoria;

  Movimentacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
  });

  bool get ehReceita => tipo == TipoMovimentacao.receita;
  bool get ehDespesa => tipo == TipoMovimentacao.despesa;

  @override
  String toString() {
    final sinal = ehReceita ? '+' : '-';
    return '#$id | ${tipo.rotulo} | $descricao | $categoria | '
        '$sinal ${formatarReal(valor)}';
  }
}
