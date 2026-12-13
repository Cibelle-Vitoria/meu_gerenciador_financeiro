/// Maior valor aceito em um cadastro (R$ 1 bilhão).
const double valorMaximo = 1000000000;

/// Converte o texto digitado em valor. Aceita "130", "130.5" e "130,50".
/// Lança FormatException se o valor não for válido.
double converterValor(String entrada) {
  final texto = entrada.trim().replaceAll(',', '.');

  // Só dígitos, com no máximo 2 casas depois do ponto.
  // Isso já barra letras, espaços e o sinal de menos.
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(texto)) {
    throw const FormatException(
      'Valor inválido. Digite um número positivo com até duas casas '
      'decimais (ex.: 150,90).',
    );
  }

  final valor = double.parse(texto);

  if (!valor.isFinite) {
    throw const FormatException('Esse número é grande demais.');
  }
  if (valor <= 0) {
    throw const FormatException('O valor precisa ser maior que zero.');
  }
  if (valor > valorMaximo) {
    throw const FormatException('O valor máximo é R\$ 1.000.000.000,00.');
  }
  return valor;
}

/// Garante que o texto não está vazio. Devolve o texto sem espaços nas pontas.
String exigirTexto(String texto, String campo) {
  final limpo = texto.trim();
  if (limpo.isEmpty) {
    throw FormatException('O campo $campo não pode ficar vazio.');
  }
  return limpo;
}
