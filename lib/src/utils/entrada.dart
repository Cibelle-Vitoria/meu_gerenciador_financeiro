import 'dart:io';

/// Mostra a pergunta e lê uma linha do teclado.
/// Se a entrada acabar (Ctrl+D / Ctrl+Z), devolve texto vazio.
String lerTexto(String pergunta) {
  stdout.write(pergunta);
  return stdin.readLineSync()?.trim() ?? '';
}
