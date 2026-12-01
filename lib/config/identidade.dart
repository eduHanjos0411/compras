import 'package:flutter/material.dart';

/// Pessoa responsável pelo aplicativo.
class Integrante {
  const Integrante({required this.nome, required this.matricula});

  final String nome;
  final String matricula;
}

/// Identificação do aplicativo e da autoria. É o único arquivo a editar para
/// definir nome, créditos, cor do tema e categorias da lista.
abstract final class Identidade {
  /// Nome exibido na barra superior e na tela "Sobre".
  static const nomeDoApp = 'Compras do Eduardo';

  /// Frase curta que descreve o propósito do aplicativo.
  static const descricao =
      'Lista de compras de peças de computador para montagem e upgrade, com '
      'armazenamento local em SQLite e envio posterior ao servidor.';

  static const turma = 'Desenvolvimento para Dispositivos Móveis — 2026';

  static const integrantes = [
    Integrante(
      nome: 'Eduardo Henrique Vieira dos Anjos',
      matricula: '242016600017',
    ),
  ];

  /// Cor semente do tema (Aula 9): o Material 3 deriva a paleta a partir dela.
  static const corSemente = Color(0xFF6A1B9A);

  /// Categorias oferecidas no formulário. A primeira é o valor padrão.
  static const categorias = [
    'Processador',
    'Placa-mãe',
    'Memória RAM',
    'Armazenamento',
    'Placa de vídeo',
    'Fonte',
    'Gabinete',
    'Periféricos',
  ];
}
