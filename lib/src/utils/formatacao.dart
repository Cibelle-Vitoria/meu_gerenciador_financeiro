/// Formata um valor no padrão brasileiro: 4350.0 -> "R$ 4.350,00".
String formatarReal(double valor) {
  final negativo = valor < 0;
  final partes = valor.abs().toStringAsFixed(2).split('.');
  final inteiro = partes[0];
  final centavos = partes[1];

  // Coloca um ponto a cada 3 dígitos, contando da direita.
  final buffer = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    if (i > 0 && (inteiro.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(inteiro[i]);
  }

  final sinal = negativo ? '-' : '';
  return '${sinal}R\$ $buffer,$centavos';
}

/// Deixa a primeira letra maiúscula: "ALIMENTAÇÃO" -> "Alimentação".
String capitalizar(String texto) {
  final limpo = texto.trim();
  if (limpo.isEmpty) return limpo;
  return limpo[0].toUpperCase() + limpo.substring(1).toLowerCase();
}
