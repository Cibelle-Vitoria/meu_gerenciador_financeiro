import 'dart:async';
import 'dart:io';

import 'package:meu_gerenciador_financeiro/meu_gerenciador_financeiro.dart';

Future<void> main() async {
  final servico = FinanceiroService();
  mostrarBoasVindas();

  var executando = true;
  while (executando) {
    mostrarMenu();
    final opcao = stdin.readLineSync();
    if (opcao == null) break; // a entrada acabou (Ctrl+D / Ctrl+Z)

    // O try fica DENTRO do laço: um erro cancela só a ação atual,
    // e o menu volta a aparecer.
    try {
      switch (opcao.trim()) {
        case '1':
          cadastrar(servico, TipoMovimentacao.receita);
        case '2':
          cadastrar(servico, TipoMovimentacao.despesa);
        case '3':
          listar(servico.movimentacoes, 'Todas as movimentações');
        case '4':
          filtrar(servico);
        case '5':
          remover(servico);
        case '6':
          await mostrarResumo(servico);
        case '0':
          executando = false;
        default:
          print('[!] Opção inválida. Digite um número de 0 a 6.');
      }
    } on FormatException catch (e) {
      print('[!] ${e.message}');
    } on FinanceiroException catch (e) {
      print('[!] ${e.mensagem}');
    } catch (e) {
      print('[!] Erro inesperado: $e');
    }
  }

  print('\nObrigada por usar o Meu Cofrinho Digital. Até logo!');
}

void mostrarBoasVindas() {
  print('=======================================');
  print('         MEU COFRINHO DIGITAL');
  print('  Seu gerenciador financeiro no terminal');
  print('=======================================');
  print('Olá! Registre receitas e despesas e acompanhe seu saldo.');
}

void mostrarMenu() {
  print('\n---------------- MENU ----------------');
  print('1. Registrar receita');
  print('2. Registrar despesa');
  print('3. Listar movimentações');
  print('4. Filtrar movimentações');
  print('5. Remover movimentação');
  print('6. Consultar resumo financeiro');
  print('0. Sair');
  stdout.write('Escolha uma opção: ');
}

void cadastrar(FinanceiroService servico, TipoMovimentacao tipo) {
  print('\n--- Nova ${tipo.rotulo.toLowerCase()} ---');

  // Cada campo é validado logo depois de digitado.
  final descricao = exigirTexto(lerTexto('Descrição: '), 'descrição');
  final valor = converterValor(lerTexto('Valor (ex.: 150,90): R\$ '));
  final categoria = exigirTexto(lerTexto('Categoria: '), 'categoria');

  final nova = servico.registrar(
    descricao: descricao,
    valor: valor,
    tipo: tipo,
    categoria: categoria,
  );
  print('${tipo.rotulo} registrada com ID ${nova.id}.');
}

void listar(List<Movimentacao> lista, String titulo) {
  print('\n--- $titulo ---');
  if (lista.isEmpty) {
    print('Nenhuma movimentação encontrada.');
    return;
  }
  for (final movimentacao in lista) {
    print(movimentacao);
  }
  print('Total de registros: ${lista.length}');
}

void filtrar(FinanceiroService servico) {
  print('\nFiltrar por:');
  print('1. Tipo (receita ou despesa)');
  print('2. Categoria');
  final escolha = lerTexto('Escolha: ');

  switch (escolha) {
    case '1':
      final resposta = lerTexto('Tipo (1 = receita, 2 = despesa): ');
      final tipo = switch (resposta) {
        '1' => TipoMovimentacao.receita,
        '2' => TipoMovimentacao.despesa,
        _ => throw const FormatException('Tipo inválido. Digite 1 ou 2.'),
      };
      listar(servico.filtrarPorTipo(tipo), '${tipo.rotulo}s');
    case '2':
      if (servico.vazio) {
        print('Ainda não há categorias cadastradas.');
        return;
      }
      print('Categorias cadastradas: ${servico.categorias.join(', ')}');
      final categoria = exigirTexto(lerTexto('Categoria: '), 'categoria');
      listar(
        servico.filtrarPorCategoria(categoria),
        'Categoria: ${capitalizar(categoria)}',
      );
    default:
      throw const FormatException('Opção de filtro inválida. Digite 1 ou 2.');
  }
}

void remover(FinanceiroService servico) {
  if (servico.vazio) {
    print('Não há movimentações para remover.');
    return;
  }
  listar(servico.movimentacoes, 'Movimentações cadastradas');

  final id = int.tryParse(lerTexto('ID que deseja remover: '));
  if (id == null || id <= 0) {
    throw const FormatException('Digite um ID numérico, como 1 ou 2.');
  }

  final removida = servico.remover(id);
  print('Movimentação #${removida.id} (${removida.descricao}) removida.');
}

Future<void> mostrarResumo(FinanceiroService servico) async {
  stdout.write('\nCarregando resumo financeiro');
  // Um ponto a cada 400 ms prova que o programa não travou durante a espera.
  final pontos = Timer.periodic(
    const Duration(milliseconds: 400),
    (_) => stdout.write('.'),
  );
  final resumo = await servico.carregarResumo();
  pontos.cancel(); // sem o cancel, o programa nunca termina

  print('\n\n========== RESUMO FINANCEIRO ==========');
  print('Receitas: ${formatarReal(resumo.totalReceitas)}');
  print('Despesas: ${formatarReal(resumo.totalDespesas)}');
  print('Saldo:    ${formatarReal(resumo.saldo)}');

  print('\nDespesas por categoria:');
  if (resumo.gastosPorCategoria.isEmpty) {
    print('  Nenhuma despesa cadastrada.');
  } else {
    resumo.gastosPorCategoria.forEach((categoria, total) {
      print('  $categoria: ${formatarReal(total)}');
    });
  }

  final maior = resumo.categoriaComMaisGastos;
  if (maior != null) {
    print(
      '\nCategoria com mais gastos: ${maior.key} '
      '(${formatarReal(maior.value)})',
    );
  }
  if (resumo.saldo < 0) {
    print('Atenção: seu saldo está negativo!');
  }
  print('=======================================');
}
