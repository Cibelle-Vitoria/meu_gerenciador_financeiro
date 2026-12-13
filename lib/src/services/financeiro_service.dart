import '../models/movimentacao.dart';
import '../models/resumo_financeiro.dart';
import '../utils/formatacao.dart';

/// Erro de regra de negócio, como um ID que não existe.
class FinanceiroException implements Exception {
  final String mensagem;
  FinanceiroException(this.mensagem);

  @override
  String toString() => mensagem;
}

class FinanceiroService {
  // A List exigida pelo enunciado. Privada: só o serviço mexe nela.
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  /// Cópia só de leitura: quem está fora não consegue dar add nem clear.
  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  bool get vazio => _movimentacoes.isEmpty;

  /// Categorias já usadas, sem repetição (um Set, como no Módulo 2).
  Set<String> get categorias => _movimentacoes.map((m) => m.categoria).toSet();

  Movimentacao registrar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    // Segunda barreira: o serviço também valida, mesmo que o menu já tenha validado.
    if (descricao.trim().isEmpty) {
      throw FinanceiroException('A descrição não pode ficar vazia.');
    }
    if (categoria.trim().isEmpty) {
      throw FinanceiroException('A categoria não pode ficar vazia.');
    }
    if (!valor.isFinite || valor <= 0) {
      throw FinanceiroException('O valor precisa ser positivo.');
    }

    final movimentacao = Movimentacao(
      id: _proximoId++,
      descricao: descricao.trim(),
      valor: valor,
      tipo: tipo,
      categoria: capitalizar(categoria),
    );
    _movimentacoes.add(movimentacao);
    return movimentacao;
  }

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) =>
      _movimentacoes.where((m) => m.tipo == tipo).toList();

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final busca = categoria.trim().toLowerCase();
    return _movimentacoes
        .where((m) => m.categoria.toLowerCase() == busca)
        .toList();
  }

  /// Remove pelo ID e devolve a movimentação removida.
  Movimentacao remover(int id) {
    final indice = _movimentacoes.indexWhere((m) => m.id == id);
    if (indice == -1) {
      throw FinanceiroException('Não existe movimentação com ID $id.');
    }
    return _movimentacoes.removeAt(indice);
  }

  double get totalReceitas =>
      filtrarPorTipo(TipoMovimentacao.receita)
          .fold(0.0, (soma, m) => soma + m.valor);

  double get totalDespesas =>
      filtrarPorTipo(TipoMovimentacao.despesa)
          .fold(0.0, (soma, m) => soma + m.valor);

  double get saldo => totalReceitas - totalDespesas;

  /// O Map exigido pelo enunciado: categoria -> total gasto.
  Map<String, double> get gastosPorCategoria {
    final totais = <String, double>{};
    for (final despesa in filtrarPorTipo(TipoMovimentacao.despesa)) {
      totais[despesa.categoria] =
          (totais[despesa.categoria] ?? 0.0) + despesa.valor;
    }
    return totais;
  }

  /// Simula a busca do resumo num servidor, que demora um pouco.
  Future<ResumoFinanceiro> carregarResumo({
    Duration atraso = const Duration(seconds: 2),
  }) async {
    await Future.delayed(atraso);
    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      gastosPorCategoria: gastosPorCategoria,
    );
  }
}
