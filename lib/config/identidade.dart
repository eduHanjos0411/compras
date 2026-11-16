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
      'Lista de compras com armazenamento local em SQLite e envio posterior '
      'ao servidor.';

  static const turma = 'Desenvolvimento para Dispositivos Móveis — 2026';

  // TODO(autoria): completar com o nome completo e a matrícula reais.
  static const integrantes = [
    Integrante(nome: 'Eduardo Anjos', matricula: '000000000'),
  ];

  /// Cor semente do tema (Aula 10): o Material 3 deriva a paleta a partir dela.
  static const corSemente = Color(0xFF2E7D32);

  /// Categorias oferecidas no formulário. A primeira é o valor padrão.
  static const categorias = ['Hortifrúti', 'Mercearia', 'Limpeza', 'Higiene'];
}
