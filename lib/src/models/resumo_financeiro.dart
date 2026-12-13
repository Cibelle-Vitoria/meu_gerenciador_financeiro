/// Foto dos totais num certo momento. É o que o carregamento assíncrono devolve.
class ResumoFinanceiro {
  final double totalReceitas;
  final double totalDespesas;
  final Map<String, double> gastosPorCategoria;

  ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.gastosPorCategoria,
  });

  /// Pode ser negativo, como o enunciado permite.
  double get saldo => totalReceitas - totalDespesas;

  /// A categoria com mais gastos, ou null se não houver despesas.
  MapEntry<String, double>? get categoriaComMaisGastos {
    if (gastosPorCategoria.isEmpty) return null;
    return gastosPorCategoria.entries.reduce(
      (a, b) => a.value >= b.value ? a : b,
    );
  }
}
